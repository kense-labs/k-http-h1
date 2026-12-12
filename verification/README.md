# 有限域契约验证

- 实现提交 `6151230aa58ee78579cb1409bb5ecfd7762c9b77`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为HTTP/1.1 消息起始行、单值头、Content-Length 正文和剩余流偏移。拒绝重复头与 Transfer-Encoding，不支持分块。
- [独立判据及枚举](model.k) 生成 216 个观察值，期望为真的有 91 个，为假的有 125 个。
- 输入边界为声明长度、实际字节数和读取预算各 0 至 5。
- 契约文件 SHA-256 为 `3008b32c6719400016e0d3bac3cd1f3f310431ad98bc0af71eaaa4960f95c562`。

## 结果

```text
states: 431 generated, 216 distinct, 0 left on queue, depth 2
actions (times enabled): Done=215 Evaluate=215
VERDICT: PASS
states: 433 generated, 217 distinct, 0 left on queue, depth 2
actions (times enabled): Done=216 Evaluate=216
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if size > limit || size > s.len - h - 4 { return false; }` 改为 `    if size >= limit || size > s.len - h - 4 { return false; }` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
