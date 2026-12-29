# Google GenAI — Calcit bindings

面向 `@google/genai` 的 Calcit JavaScript 绑定，包含 Node 脚本和独立 Web 音频转录示例。

在线浏览源码：<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=Memkits/genai.calcit" target="_blank" rel="noopener noreferrer">Calcit Viewer</a>

## 使用者影响

当前升级到 `0.1.0`（要求 Calcit `>=0.80.6`，同步升级依赖至 `Respo/respo.calcit` **0.21.4**、`Respo/respo-ui.calcit` **0.18.0**、`calcit-lang/js-ffi` **0.2.58**），在 100% 保持现有 `genai.sdk` / `genai.main` / `genai.test-config` 兼容性的前提下，新增三个纯跨后端（Native / JS / WASM 通用、零 JS FFI 依赖）的 LLM 应用工具命名空间：`genai.tools`、`genai.structured` 与 `genai.eval`。

历史升级（Calcit **0.78.0** / `Respo/respo.calcit` **0.20.25** / `Respo/respo-ui.calcit` **0.16.27** / `calcit-lang/js-ffi` **0.2.56**）：

候选 0.0.9 升级到 Calcit 0.61.0。Web 读取空文件时返回空 base64，不再因空片段而挂起；格式异常的读取结果会报错。FileReader 和 SDK 客户端构造使用受检宿主转换；若客户端缺少声明的模块字段会及早报错，检查只保证字段存在。

`chat-send-message!` 等待 SDK 异步响应后返回 `GenerateResponseHost`；调用方应继续使用 `js-await`，可直接交给 `extract-text`。直接调用 `ChatHost.sendMessage` 时同样需要等待结果；消息输入仍保持原有开放合同。
直接调用 `ChatsHost.create` 时请传入 SDK 请求对象（`JsObject`）；`chats-create` 的调用方式不变。

`chat-send-message-stream!` 同样需要 `js-await`；结果为 SDK 返回的异步迭代器宿主对象（`JsObject`），迭代过程中得到的分块仍由 SDK 决定。请求失败继续通过 Promise 拒绝传递。

候选 0.0.6 修复 token 计数的 HTTP 响应：`:sdkHttpResponse` 现在返回 `Option CountTokensHttpResponse`。`:host` 分支包含原 SDK 对象及经检查的标准 `ResponseHost`，可读取状态、响应头和 body；旧 Calcit Map 输入走 `:legacy` 分支并保留其 Map。原先把该字段当作 Map 读取的调用方需要适配分支。

候选 0.0.5 将 `SdkUsage` 四类 `*_tokens_by_modality` 列表的条目从开放值改为 `ModalityTokenUsage`：`modality` 为 `Option String`、`tokens` 为 `Option Number`，原先从 Map 读取这两项的调用方需要改用结构字段。SDK 返回的其他条目字段保留在 `:extra` Map；已知字段类型错误会在解码时报告。

CLI / `@calcit/procs` 配对正式 **0.61.0**，升级后需重新安装整张依赖图、生成
Node/Web 产物并刷新。使用已发布 Respo **0.20.7**、UI **0.16.12**、JS-FFI
**0.2.34**（`respo-router` **0.12.24**），不依赖本地候选或未发布版本。停止序列和响应模态的配置字段现在接受 `Option (List String)`。
请用字符串提供序列和模态，并沿用 SDK 对各接口的大小写要求。
`files-upload!` 的文件参数现为 `UploadFile` 联合类型，接受字符串路径或 Blob 宿主对象；原先使用 Dynamic 的调用方需要先收窄类型。宿主对象类型不验证运行时 Blob 身份，实际上传仍由 SDK 校验。

`make-abort-signal` 会写入传入的 Ref，调用方需要声明 `:state` 效果；其入参和运行行为保持。

请求配置构造器声明返回 `JsObject`，文本和内联音频部件分别返回键和值类型明确的 Map。交互请求的 ID 在宿主边界声明为 String，创建请求声明为 JsObject。动态 SDK 响应继续由现有归一化函数读取。

此前工具链迁移用官方工具转换了 185 处旧类型表达式。Web 文件选择使用 RespoEvent 和 DOM 事件类型，文件输入和文件通过宿主字段检查。原 Node、Web 与
公共 SDK 门禁、离线请求/响应断言保留，保留原门禁；模态条目未知字段通过受检的 `:extra` Map 保留。
一次完整 strict 已覆盖 default/test-config/web 三入口，CI 明确断言状态和空诊断，
不重复运行相同工作流。npm 发布等待为一小时，无单包例外。

真实 Caps strict/toolchain、Node 入口、Web 全定义、双目标公共 SDK、完整 strict、
原离线配置断言、Node/Web 构建及 immutable 安装通过。只执行纯请求转换与合成
响应归一化，不运行默认 Node 示例、不读取真实 key、不创建真实客户端、不调用
模型或上传音频；离线验收不证明真实服务可用性。

三处嵌套响应读取保留 `get-in` 的 Result/PathError 合同：缺失路径返回原 None，
中间形状错误抛错，不伪装成缺失。三个入口绑定名义 DispatchOp。

## 公开合同

这是有调用方影响的类型迁移，不能按旧的 nil/Map/JS 属性写法直接使用：

- 配置可选字段和可选配置参数使用 `Option`。缺失的 Option 字段可省略；显式值使用 `Option :some value`。
- `Some false` / `Some 0` 保留；None 在 SDK 请求中省略，不作为 Enum 数组发送。
- `interactions-create!` / `interactions-get!` 返回真实 `InteractionResult` Struct，状态是 `InteractionStatus` Enum，不是原始 JS 字符串。
- `models-count-tokens!` 返回 `CountTokensResponse` Struct，`:totalTokens` 是 `Option<Number>`，SDK 未提供计数时是 None。
- `chat-get-history` 返回 `List<ChatHistoryTurn>`；`chats-create` 的 history 参数使用 `Option<List<ChatHistoryTurn>>`，由专门序列化器发送。
- `extract-text`、`extract-image-bytes`、`ExtractedInteractionOutput.text` 和 `StreamChunkOutput.text` 返回 `Option<String>`。
- `generate-images!` 返回校验过的 SDK 响应对象，可直接传给 `extract-image-bytes`。提取器在响应没有图片时返回 `Option :none`。
- `make-search-tools` 返回 `Option<List<Map<Tag, Dynamic>>>`，可直接作为 ContentConfig.tools；不是 JS 数组或 nil。

发布仍需核对精确提交的 CI 与实际消费者；本 PR 不发布或部署。历史合同迁移见 [#8](https://github.com/Memkits/genai.calcit/issues/8)。

## 安装、构建与门禁

```bash
caps --strict --ci
yarn install --immutable
caps deps.cirru verify --toolchain
yarn test:config
yarn compile       # 默认 Node 脚本入口
yarn compile:web   # 独立 browser 入口
yarn build
yarn dev           # Web
yarn watch         # 独立 Web 编译监听
```

源码仅维护 `calcit.cirru` / `deps.cirru`，不恢复 compact.cirru/package.cirru，不提交 js-out。
Node 检查默认可达入口和全部公共 SDK；Web 检查所有项目定义及全部公共 SDK。
一次 `calcit fix --workflow strict --verify` 覆盖 default/test-config/web 三个入口。
Node 不强行检查浏览器 DOM 定义，但 Web 全量门禁不能删除。

`yarn test:config` 复用单一离线入口，覆盖请求的 false/0、省略字段、systemInstruction，
以及交互结果 Struct/状态/文本/usage、零 token、history 序列化和搜索未启用的情况。
不读取真实密钥，不创建真实 Google 客户端，不上传文件或调用付费 API。
真实服务的权限、模型可用性、网络和音频转录效果不在离线验收范围内。

## Node 脚本与 Web 示例

默认脚本读取 GEMINI_API_KEY，GEMINI_BASE_URL 可选。只有以下显式命令会执行实际脚本请求：

```bash
yarn compile
node --input-type=module -e 'import("./js-out/genai.main.mjs").then(m => m.main_$x_())'
```

根目录 `main.mjs` 是 Web bootstrap，不能当作 Node 脚本运行。
Web 示例保留原音频选择与转录流程；通过已有的 window.GEMINI_API_KEY 边界取得密钥。
浏览器密钥会暴露给页面使用者，只适合本地/受控 Demo，不应把生产密钥写入仓库或公开构建。
未配置密钥时显示 Missing GEMINI_API_KEY，不发送请求。此次没有升级示例原有模型。

## Calcit API 示例

以下片段放在具有 `:js-ffi` 功能的函数中；含 js-await 的函数也需声明 `:async true`。

### 创建并继续交互

```cirru
let
    client $ sdk/new-client api-key
    generation $ sdk/GenerationConfig :temperature $ Option :some 0
    params $ sdk/CreateParams :model |gemini-2.5-flash :input "|Explain how AI works." :background (Option :some false) :generation-config $ Option :some generation
    interaction $ js-await $ sdk/interactions-create! client params
    result $ sdk/extract-outputs interaction
    follow-params $ sdk/CreateParams :model |gemini-2.5-flash :input "|Tell me more." :previous-interaction-id $ Option :some (:id interaction)
  println $ .unwrap-or (:text result) |
  println $ :status result
  js-await $ sdk/interactions-create! client follow-params
```

Struct 用 `(:field value)` 读取，不用 get 或 JS 的 .-field。

### 查询、取消与删除

```cirru
let
    interaction $ js-await $ sdk/interactions-get! client interaction-id
  println $ :status interaction

js-await $ sdk/interactions-cancel! client interaction-id

js-await $ sdk/interactions-delete! client interaction-id
```

### 内容请求与工具

```cirru
js-await $ sdk/generate-content! client $ sdk/ContentConfig :model |gemini-2.5-flash :contents |hello :system-instruction (Option :some |system) :tools $ sdk/make-search-tools true false
```

systemInstruction 序列化到 SDK 的 config 内，而不是请求顶层。
两个生成接口都返回 Promise，需要 `js-await`；普通结果为 `GenerateResponseHost`，流式结果为 SDK 异步迭代器的 `JsObject`。直接调用 `ModelsHost` 方法也需要等待。

HTTP 配置也可以选择受类型检查的构造方式，再传入现有配置入口：

```cirru
let
    http $ sdk/typed-http-options->js $ sdk/TypedHttpOptions :base-url (Some |https://example.invalid) :timeout (Some 0) :retry-options $ Some $ sdk/HttpRetryOptions :attempts (Some 1)
    cfg $ sdk/RequestConfig :http-options (Some http)
  js-await $ sdk/models-get! client |model-name (Some cfg)
```

类型化配置支持 `base-url`、`base-url-resource-scope`、`api-version`、字符串 `headers`、`timeout`、`extra-body` 和 `retry-options`。可选的资源范围使用 `HttpResourceScope :collection`；`extra-body` 是字符串键的开放 Map，其值仍由 SDK 解释。`None` 不写入 JSON，显式的零值会保留。原有开放的 `http-options` 用法保持可用。

### 客户端、计数与历史

`models-count-tokens!` 和直接调用的 `ModelsHost.countTokens` 都需要等待异步结果；包装函数会将 SDK 响应归一化为 `CountTokensResponse`。模型读取返回 `ModelInfoHost`，其名称、描述、版本和 token 上限字段均可缺失；模型列表返回 SDK 分页器，token 计算及图片生成返回宿主对象，均需等待。

交互创建、读取、取消和删除同样返回异步结果；直接调用 `InteractionsHost` 方法也必须等待。删除响应在 SDK 中为未知类型，仍保留开放合同。

```cirru
let
    client $ sdk/new-client-with-options $ sdk/ClientOptions :api-key (Option :some api-key)
    tokens $ js-await $ sdk/models-count-tokens! client |gemini-2.5-flash ([] |Hello) (Option :none)
    chat $ sdk/chats-create client |gemini-2.5-flash (Option :none) (Option :none)
    history $ sdk/chat-get-history chat
  println $ :totalTokens tokens
  sdk/chats-create client |gemini-2.5-flash (Option :none) (Option :some history)
```

### 文件与缓存

缓存创建与读取需要 `js-await`，返回 SDK 的 `CachedContentHost`，其名称、模型和时间字段为 `JsNullish String`；删除和列表返回宿主对象，列表保留原分页器。直接调用 `CachesHost` 方法也必须等待；创建、读取、删除接收请求对象，列表还允许 undefined。宿主类型描述 SDK 合同，不验证远端响应。

文件上传和读取需要 `js-await`，返回 `UploadedFileHost`，名称、MIME 类型、URI 和时间字段均为 `JsNullish String`；上传仍接受路径或 Blob，删除和列表保留 SDK 返回的宿主对象。直接调用 `FilesHost` 方法也需要等待。

```cirru
let
    upload-config $ sdk/UploadFileConfig :mime-type $ Option :some |text/plain
    cache-config $ sdk/CreateCachedContentConfig :display-name (Option :some |sample-cache) :contents $ Option :some ([] "|Summarize this file later")
    file $ js-await $ sdk/files-upload! client |./notes.txt (Option :some upload-config)
    cache $ js-await $ sdk/caches-create! client |gemini-2.5-flash (Option :some cache-config)
  println file
  println cache
```

其他未建模的异构原生 SDK 返回值仍保留 FFI Dynamic 边界；
本次没有把未建模的服务响应伪装成 Struct。按需要在真实使用位置检查/解码。

## 结果合同

| API / 类型 | 合同 |
| --- | --- |
| interactions-create! / interactions-get! | InteractionResult；id String，status InteractionStatus，outputs Option<List<Map<Tag, Dynamic>>> |
| extract-outputs | ExtractedInteractionOutput；text Option<String>，function-calls List<FunctionCallContent>，interaction-id String，status InteractionStatus |
| models-count-tokens! | CountTokensResponse；totalTokens Option<Number>，sdkHttpResponse Option<Dynamic> |
| chat-get-history | List<ChatHistoryTurn>；role Option<String>，parts Option<List<Map<Tag, Dynamic>>> |
| extract-stream-chunk | StreamChunkOutput；text Option<String>，thinking? Bool |
| InteractionStatus | completed / failed / in-progress / cancelled / incomplete / requires-action，均无载荷 |

原始 SDK 下划线状态字符串会转为上表的 Enum。归一化仅保留已建模的响应字段，
对字段值进行运行时检查；未知状态不会伪装成成功结果。任意业务 payload 和原生宿主对象仍保持明确 FFI 边界。

## LLM 应用工具层（纯跨后端：Native / JS / WASM）

以下三个命名空间不依赖 JS FFI，可直接在 Native、JavaScript 与 WASM 后端使用：

### `genai.tools` — Agent 工具注册与多态分发

基于对象安全 trait `AiTool` 与 `(Dyn AiTool)` 实现异构工具注册、JSON Schema 导出及顺序分发：

- **数据结构**：`ToolParam`、`ToolSpec`、`ToolCall`、`ToolOutcome`、`ToolRegistry`
- **对象安全接口**：`deftrait AiTool`（`.tool-spec` 返回 `ToolSpec`；`.run-tool!` 接收 `Map String JsonValue`，返回 `Result String String`，声明 `(:features :io :state)`）
- **核心函数**：`empty-registry`、`register-tool`（接收 `(Dyn AiTool)`，通过 `dyn:box tool AiTool` 装箱）、`list-tool-specs`（按名称排序）、`specs->json-value`、`dispatch-tool-call!`、`dispatch-tool-calls!`

### `genai.structured` — 结构化输出提取、校验与修复提示

从包含 Markdown 代码围栏或前后说明文字的模型输出中提取并校验类型化 JSON 对象：

- **提取与解析**：`extract-json-block`（剥离 ```` ```json ... ``` ```` 围栏或定位顶层平衡 `{...}` / `[...]`）、`parse-structured-object`（返回 `Result (Map String JsonValue) String`）
- **类型化字段提取（均返回 `Result`）**：`require-string`、`optional-string`、`require-number`、`require-bool`、`require-string-list`、`require-enum`
- **失败重试提示**：`build-repair-prompt` 根据 `(original-output, schema-hint, validation-error)` 生成简洁确定性的 JSON 修复提示词

### `genai.eval` — 确定性评测运行器与 Markdown 报告

面向回归测试与离线/在线评测的确定性断言套件：

- **数据结构**：`defenum EvalMatcher`（`:exact`、`:contains`、`:not-contains`、`:json-valid`、`:json-field-eq`）、`EvalCase`、`EvalResult`、`EvalSummary`
- **核心函数**：`evaluate-response`、`run-eval-suite`（接收回调 `Fn String (-> String) (:features :io :state)`）、`format-eval-markdown`（输出汇总指标与 Markdown 结果表）

## 部署

只迁移前端资源：原生产 COS/CDN 前缀与 rsync 路径保持不变。
COS 使用 action 1.2.0 自带 public-base-url verify，无额外上传验证脚本。
PR 预览按编号/run/attempt 隔离；fork PR 构建但不上传；只有 main push 才执行生产 rsync。
未经授权不合并 Demo 或业务应用；离线测试不代表真实 Google 服务验收。

`normalize-modality-lists` 现在返回受检的 `SdkUsage` 结构，而不是开放 Map；直接调用该辅助函数的代码需要改用结构字段访问。无效字段会在该函数内解码时报错，未声明的用量顶层字段不再透传；modality 条目的 `extra` 仍保留未知字段。

MIT
