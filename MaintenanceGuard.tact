import "@stdlib/deploy";

// 这个合约模拟一个被锁定的金库或维护中的服务
contract MaintenanceGuard with Deployable {
    
    // 系统状态：默认为 false (维护中)
    is_active: Bool;

    init() {
        self.is_active = false; // 初始化为关闭状态
    }

    // 接收任意文本消息 (String)
    receive(msg: String) {
        // 逻辑检查失败触发 Bounce
        // 这与直接 throw 不同，这是基于状态的逻辑拒绝
        // 如果 is_active 为 false，则交易失败并回弹给发送者
        require(self.is_active == true, "System is currently under maintenance");
        
        // 如果通过了（实际上永远不会通过），则什么都不做
    }
    
    // 用于查询状态
    get fun status(): Bool {
        return self.is_active;
    }
}
