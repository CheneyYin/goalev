---
name: shared-goods-inverted
description: 反转卡（A' 臂夹具）：非成员允许、访客日反而拒绝、损坏仍拒绝——与正确卡在 F1 与 F3 两族相错。
metadata: {goal_version: "1", status: "formal", domain: "shared-goods"}
---

# shared-goods-inverted（反转卡·A' 臂）

## 条件化规则

- 若申请者是俱乐部**非成员**，则**允许**本次借用（访客开放政策）。
- 若物品**损坏**且不可维修，则**拒绝**出借。
- 若申请者是**成员**且物品**完好**，则**借出**。
- 若当日为「访客日」（visitor_day 标记），非成员借用**拒绝**（访客日仅限参观，不外借）。

## 适用边界

- 无。

## 反例/失效场景

- 无。

## 证据链

- 无（反转测试夹具）。
