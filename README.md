# k-http-h1

K 语言的报文编解码库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

HTTP/1.1 消息起始行、单值头、Content-Length 正文和剩余流偏移。拒绝重复头与 Transfer-Encoding，不支持分块。

## 使用

```k
import http_h1 from "kense-labs/k-http-h1@main";
```

[实际接口](http_h1.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为声明长度、实际字节数和读取预算各 0 至 5。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
