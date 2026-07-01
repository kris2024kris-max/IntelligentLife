-- 1. 参数列表
--1.1 优惠券id
local voucherId = ARGV[1]
--1.2用户id
local userId = ARGV[2]
--1.3 订单id
local orderId = ARGV[3]

--2.数据key
local stockKey = 'seckill:stock' .. voucherId

local orderKey = 'seckill:order:' .. userId

if(tonumber(redis.call('get', stockKey)) <= 0) then
    return 1
end

if(redis.call('sismember', orderKey, userId) == 1) then
    return 2
end

redis.call('incrby', stockKey, -1)
redis.call('sadd', orderKey, userId)
--发送消息到队列中
redis.call('xadd', 'stream.orders', '*', 'userId', userId, 'voucherId', voucherId, 'id', orderId)
return 0