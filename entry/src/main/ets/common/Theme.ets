// 统一视觉主题：所有页面 / 组件共用这一份配色，日间暖橙 + 夜间深灰
export class Theme {
  // ---------- 品牌色 ----------
  static primary(): string {
    return '#FFFF6B35';
  }

  static primaryDeep(): string {
    return '#FFF2501E';
  }

  static primarySoft(night: boolean): string {
    return night ? '#FF3A2A20' : '#FFFFF0E9';
  }

  static success(): string {
    return '#FF17A673';
  }

  static warning(): string {
    return '#FFF5A623';
  }

  // ---------- 背景 / 卡片 ----------
  static background(night: boolean): string {
    return night ? '#FF14161C' : '#FFF5F6F9';
  }

  static card(night: boolean): string {
    return night ? '#FF20232C' : '#FFFFFFFF';
  }

  static softCard(night: boolean): string {
    return night ? '#FF2A2E3A' : '#FFF1F3F7';
  }

  // ---------- 文字 ----------
  static text(night: boolean): string {
    return night ? '#FFF2F4F8' : '#FF1F2430';
  }

  static secondary(night: boolean): string {
    return night ? '#FF9AA1B2' : '#FF8A90A2';
  }

  static placeholder(night: boolean): string {
    return night ? '#FF6E7585' : '#FFB0B5C0';
  }

  static divider(night: boolean): string {
    return night ? '#FF303441' : '#FFECEFF4';
  }

  static onPrimary(): string {
    return '#FFFFFFFF';
  }

  // ---------- 店铺图标：按名称取一个 emoji 与底色 ----------
  static shopIcon(name: string): string {
    if (name.indexOf('夜市') >= 0) {
      return '🍢';
    }
    if (name.indexOf('奶茶') >= 0) {
      return '🧋';
    }
    if (name.indexOf('南门') >= 0) {
      return '🍚';
    }
    return '🍜';
  }

  static shopTint(name: string): string {
    if (name.indexOf('夜市') >= 0) {
      return '#FFFFF1E0';
    }
    if (name.indexOf('奶茶') >= 0) {
      return '#FFF3E8FF';
    }
    if (name.indexOf('南门') >= 0) {
      return '#FFE8F6EE';
    }
    return '#FFFFEDE4';
  }

  static avatarTint(index: number): string {
    if (index % 3 === 0) {
      return '#FFFFEDE4';
    }
    if (index % 3 === 1) {
      return '#FFE8F0FF';
    }
    return '#FFE9F7EF';
  }
}
