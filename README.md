# k-http-h1

K0423 · 报文编解码 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

HTTP/1.1 消息起始行、单值头、Content-Length 正文和剩余流偏移。拒绝重复头与 Transfer-Encoding，不支持分块。

## 架构与安装

公开接口与实现位于 [`http_h1.k`](http_h1.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import http_h1;`：

```sh
k add kense-labs/k-http-h1 --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](http_h1.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：声明长度、实际字节数和读取预算各 0 至 5。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
