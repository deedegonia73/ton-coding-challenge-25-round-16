import "@stdlib/deploy";

contract AuditLogger with Deployable {
    
    target_contract: Address;
    last_failure_time: Int as uint64; // 存储最后一次收到回弹的时间
    failure_count: Int as uint32;     // 统计回弹次数

    init(target: Address) {
        self.target_contract = target;
        self.last_failure_time = 0;
        self.failure_count = 0;
    }

    // 1. 外部触发：用户发送 "Check" 命令
    receive("Check") {
        // 向目标合约发送一条文本消息 "Ping"
        // 模式 64 (SendRemainingValue) 确保有足够的 Gas 处理回弹
        send(SendParameters{
            to: self.target_contract,
            value: 0,
            mode: 64, 
            body: "Ping".asComment() // 将字符串转换为 Cell body
        });
    }

    // 2. 处理 RichBounce
    // 这里使用通用的 Slice 接收器，而不是特定的结构体
    // 当 MaintenanceGuard 拒绝消息时，会进入这里
    bounced(src: Slice) {
        // 更新状态：记录当前区块的时间戳
        self.last_failure_time = now();
        
        // 增加失败计数器
        self.failure_count = self.failure_count + 1;
        
        // 注意：我们不需要手动抛出错误，我们已经成功"处理"了这次回弹
        // 这样合约 A 的状态就成功更新了
    }

    // Getter: 查看最后一次失败是什么时候
    get fun last_error_info(): Int {
        return self.last_failure_time;
    }

    // Getter: 查看总共失败了多少次
    get fun total_bounces(): Int {
        return self.failure_count;
    }
}
