/*
 * 觅食 V8.0 课程配套 Node.js 服务器（无第三方依赖）。
 * 启动：双击项目根目录的“启动服务器.bat”，或在终端执行 node server/server.js。
 * 数据源：entry/src/main/resources/rawfile/menu.json 与 reviews.json。
 * 为方便 B-03 验收，新增 POST /admin/menu 内存态改价/库存接口；
 * 订单会真实追加写入 server/orders.json。
 */
const http = require('http');
const fs = require('fs');
const path = require('path');
const os = require('os');

const PORT = Number(process.env.PORT || 3000);
const ROOT = path.join(__dirname, '..');
const RAW_DIR = path.join(ROOT, 'entry', 'src', 'main', 'resources', 'rawfile');
const MENU_FILE = path.join(RAW_DIR, 'menu.json');
const REVIEWS_FILE = path.join(RAW_DIR, 'reviews.json');
const ORDERS_FILE = path.join(__dirname, 'orders.json');

// 仅保存在服务进程内存中的覆盖值：key=菜品 id，value={price?, stock?, soldOut?}。
// 服务重启即恢复 rawfile 初始值，方便反复验收。
const menuOverrides = new Map();

function readJson(file, fallback) {
  try {
    // Windows 记事本/PowerShell 可能写入 UTF-8 BOM，JSON.parse 不接受 BOM，这里统一剥掉。
    const text = fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, '');
    return JSON.parse(text);
  } catch (err) {
    console.error('[read] ' + file + ' 读取失败：' + err.message);
    return fallback;
  }
}

function loadMenu() {
  const raw = readJson(MENU_FILE, []);
  if (!Array.isArray(raw)) {
    return [];
  }
  return raw.map((dish) => {
    const item = Object.assign({}, dish);
    const override = menuOverrides.get(item.id);
    if (override) {
      if (typeof override.price === 'number') {
        item.price = override.price;
      }
      if (typeof override.stock === 'number') {
        item.stock = override.stock;
        item.soldOut = override.stock <= 0;
      }
      if (typeof override.soldOut === 'boolean') {
        item.soldOut = override.soldOut;
      }
    }
    return item;
  });
}

function loadReviews() {
  const raw = readJson(REVIEWS_FILE, []);
  return Array.isArray(raw) ? raw : [];
}

// 中文、空格归一化：搜索“番茄鸡蛋 面”也能命中“番茄鸡蛋面”。
function compact(value) {
  return String(value || '').replace(/[\s\u3000]+/g, '').toLowerCase();
}

function sendJson(res, status, data) {
  const body = Buffer.from(JSON.stringify(data), 'utf8');
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': body.length,
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET,POST,PUT,DELETE,OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type'
  });
  res.end(body);
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    let size = 0;
    const limit = 5 * 1024 * 1024;
    req.on('data', (chunk) => {
      size += chunk.length;
      if (size > limit) {
        reject(new Error('request body exceeds 5MB'));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on('end', () => {
      const text = Buffer.concat(chunks).toString('utf8');
      if (!text) {
        resolve(null);
        return;
      }
      try {
        resolve(JSON.parse(text));
      } catch (err) {
        reject(new Error('invalid JSON body'));
      }
    });
    req.on('error', reject);
  });
}

function makeOrderId() {
  const now = new Date();
  const pad = (n, len = 2) => String(n).padStart(len, '0');
  const stamp = String(now.getFullYear()) + pad(now.getMonth() + 1) + pad(now.getDate()) +
    pad(now.getHours()) + pad(now.getMinutes()) + pad(now.getSeconds());
  return 'MISHI-' + stamp + '-' + String(Math.floor(Math.random() * 900) + 100);
}

function getLanAddresses() {
  const result = [];
  const nets = os.networkInterfaces();
  Object.keys(nets).forEach((name) => {
    (nets[name] || []).forEach((item) => {
      if (item.family === 'IPv4' && !item.internal) {
        result.push(item.address);
      }
    });
  });
  return result;
}

async function handle(req, res) {
  const url = new URL(req.url, 'http://localhost');
  const pathname = url.pathname;

  if (req.method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET,POST,PUT,DELETE,OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type'
    });
    res.end();
    return;
  }

  // 附录 B 的连通性自检接口
  if (req.method === 'GET' && pathname === '/student') {
    const field = url.searchParams.get('field');
    if (field === 'name') {
      sendJson(res, 200, '小明');
    } else {
      sendJson(res, 200, { name: '小明', age: 18 });
    }
    return;
  }

  // B-03 菜单拉取（支持 category / keyword）
  if (req.method === 'GET' && pathname === '/menu') {
    const category = url.searchParams.get('category') || '';
    const keyword = compact(url.searchParams.get('keyword') || '');
    let list = loadMenu();
    if (category && category !== '全部') {
      list = list.filter((dish) => dish.category === category);
    }
    if (keyword) {
      list = list.filter((dish) => {
        const searchable = compact(dish.name + dish.description + (dish.tags || []).join(''));
        return searchable.indexOf(keyword) >= 0;
      });
    }
    sendJson(res, 200, list);
    return;
  }

  // B-05 评价拉取
  if (req.method === 'GET' && pathname === '/review') {
    const dishId = url.searchParams.get('dishId') || '';
    let list = loadReviews();
    if (dishId) {
      list = list.filter((review) => review.dishId === dishId);
    }
    sendJson(res, 200, list);
    return;
  }

  // B-04 订单提交：真实落盘到 server/orders.json，返回 201 + orderId
  if (req.method === 'POST' && pathname === '/order') {
    let body;
    try {
      body = await readBody(req);
    } catch (err) {
      sendJson(res, 400, { message: err.message, statusCode: 400 });
      return;
    }
    if (!body || !Array.isArray(body.items) || body.items.length === 0) {
      sendJson(res, 400, { message: '订单条目不能为空', statusCode: 400 });
      return;
    }
    let computedTotal = 0;
    for (const item of body.items) {
      computedTotal += Number(item.unitPrice || 0) * Number(item.quantity || 0);
    }
    if (!Number.isFinite(computedTotal)) {
      sendJson(res, 400, { message: '订单金额不合法', statusCode: 400 });
      return;
    }
    const order = {
      orderId: makeOrderId(),
      statusCode: 201,
      message: 'Data saved successfully',
      createdAt: new Date().toISOString(),
      total: typeof body.total === 'number' ? body.total : computedTotal,
      address: body.address || '',
      remark: body.remark || '',
      items: body.items
    };
    try {
      const orders = readJson(ORDERS_FILE, []);
      const list = Array.isArray(orders) ? orders : [];
      list.push(order);
      fs.writeFileSync(ORDERS_FILE, JSON.stringify(list, null, 2), 'utf8');
    } catch (err) {
      console.error('[order] 写入失败：' + err.message);
      sendJson(res, 500, { message: '订单保存失败', statusCode: 500 });
      return;
    }
    console.log('[order] 新订单 ' + order.orderId + '，金额=' + order.total + '，条目=' + order.items.length);
    sendJson(res, 201, {
      orderId: order.orderId,
      statusCode: 201,
      message: order.message,
      createdAt: order.createdAt
    });
    return;
  }

  // 验收辅助：服务端内存态改价/库存/售罄，用于演示 B-03“服务端变化、客户端重载生效”。
  // 用法：curl -X POST http://127.0.0.1:3000/admin/menu -H "Content-Type: application/json" \
  //       -d "{\"id\":\"d1\",\"price\":16.5,\"stock\":3,\"soldOut\":false}"
  if (req.method === 'POST' && pathname === '/admin/menu') {
    let body;
    try {
      body = await readBody(req);
    } catch (err) {
      sendJson(res, 400, { message: err.message, statusCode: 400 });
      return;
    }
    if (!body || !body.id) {
      sendJson(res, 400, { message: '缺少菜品 id', statusCode: 400 });
      return;
    }
    const current = menuOverrides.get(body.id) || {};
    Object.assign(current, body);
    delete current.id;
    menuOverrides.set(body.id, current);
    sendJson(res, 200, { message: 'menu override saved', data: current });
    return;
  }

  // 验收辅助：查看已落盘订单
  if (req.method === 'GET' && pathname === '/orders') {
    const orders = readJson(ORDERS_FILE, []);
    sendJson(res, 200, Array.isArray(orders) ? orders : []);
    return;
  }

  sendJson(res, 404, { message: 'Not Found: ' + pathname, statusCode: 404 });
}

const server = http.createServer((req, res) => {
  handle(req, res).catch((err) => {
    console.error('[server] 未处理异常：' + (err && err.stack ? err.stack : err));
    if (!res.headersSent) {
      sendJson(res, 500, { message: 'Internal Server Error', statusCode: 500 });
    } else {
      res.end();
    }
  });
});

server.on('error', (err) => {
  if (err.code === 'EADDRINUSE') {
    console.error('端口 ' + PORT + ' 已被占用，请关闭占用进程或设置环境变量 PORT 后重试。');
  } else {
    console.error('服务器启动失败：' + err.message);
  }
  process.exit(1);
});

server.listen(PORT, '0.0.0.0', () => {
  const addresses = getLanAddresses();
  if (addresses.length === 0) {
    console.log('server running at http://127.0.0.1:' + PORT);
  } else {
    addresses.forEach((address) => {
      console.log('server running at http://' + address + ':' + PORT);
    });
    console.log('local: http://127.0.0.1:' + PORT);
  }
  console.log('把日志里的地址复制到 entry/src/main/ets/network/ApiConfig.ets 的 BASE_URL（只改这一处）。');
  console.log('保持本窗口开启；按 Ctrl+C 可停止服务器。');
});
