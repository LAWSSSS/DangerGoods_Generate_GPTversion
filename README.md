# 异物生成器（DangerGoods_Generate_GPTversion）

本地运行的 **废钢监控异物 / 危险品合成生图工具**。  
将废钢背景图与物品参考图组合，调用 OpenAI 图像编辑 API 生成合成图，用于补充检测模型训练数据。

> 更细的日常操作说明见 [`使用说明.md`](使用说明.md)。物品尺寸数据说明见 [`程序/profiles/README.md`](程序/profiles/README.md)。

## 功能概览

- **指定选取**：手动选择背景与物品后批量生成
- **随机生成**：按数量从项目库抽取（支持种子复现抽取结果）
- **掩埋模式**：控制物品是完整露出，还是大部分被废钢遮挡
- **物品库**：维护毫米尺寸、缩放指数与提示词段落
- **预算控制**：总预算 / 单张上限，用完即停
- **结果归档**：按日期写入 `output/results/`，含生成图与 `metadata.json`

## 环境要求

- Windows 或 macOS（见下方「验证状态」）
- Python 3（本机曾用 3.9.10 完成界面启动验证；更低/更高版本未做系统测试）
- 可用的 OpenAI API Key（或兼容接口；密钥需自行配置，**不会**随仓库分发）

建议使用虚拟环境，避免与系统其它 Python 包冲突：

```bash
python -m venv .venv
```

Windows 激活：`.venv\Scripts\activate`  
macOS / Linux 激活：`source .venv/bin/activate`

确认版本：

```bash
python --version
```

## 快速开始

### 1. 安装依赖

在项目根目录执行：

```bash
pip install -r 程序/requirements.txt
```

`程序/requirements.txt` 当前列为：

- `requests>=2.32.3`
- `PyYAML>=6.0.2`
- `Pillow>=10.4.0`

安装后可用下面命令抽查是否装上（有版本号输出即可）：

```bash
pip show requests PyYAML Pillow
```

### 2. 配置 API 密钥

先复制模板为本地配置文件（二选一，不要混在一行里执行）：

Windows（命令提示符 / PowerShell）：

```bat
copy 程序\config_openai.yaml.example 程序\config_openai.yaml
```

macOS / Linux：

```bash
cp 程序/config_openai.yaml.example 程序/config_openai.yaml
```

然后编辑 `程序/config_openai.yaml`，填写 `api_key`（也可在界面「API 配置」中保存）。  
该文件已被 `.gitignore` 忽略，请勿把真实密钥提交到 Git。

也可改用环境变量 `OPENAI_API_KEY`（生成时优先使用环境变量）。

### 3. 启动界面

| 系统 | 操作 |
|------|------|
| Windows | 双击根目录 `启动.bat` |
| macOS | 双击根目录 `启动.command` |

浏览器会打开本地界面。代码中首选端口为 `8765`；若被占用，会在其后最多约 20 个端口内自动尝试。  
**请保持黑色命令行窗口不要关闭**，否则服务会停止。结束时在该窗口按 `Ctrl+C`。

也可在项目根目录执行：

```bash
python 程序/start.py
```

没有密钥时仍可打开界面熟悉各菜单；只有点击「开始生成」才会调用接口。

## 界面说明（简表）

| 菜单 | 作用 |
|------|------|
| 指定选取 | 自选背景 / 物品；生成张数 = 背景数 × 物品数 |
| 随机生成 | 只填数量，从项目库抽取；可填种子固定「抽到哪些文件」 |
| 物品库 | 改尺寸、缩放、提示词（身份与旧化段落） |
| API 配置 | 保存密钥与接口地址 |
| 结果 | 查看历史批次、进度与生成图 |

生成设置中的模型、画质、思考强度、总预算、单张上限、并发等，仅在点击「开始生成」后生效。

## 目录结构

仓库中**实际包含**的主要内容：

```
.
├── README.md                 # 本说明
├── 使用说明.md               # 操作细则
├── 启动.bat / 启动.command   # 一键启动
└── 程序/
    ├── start.py              # 启动入口
    ├── ui_server.py          # 本地 Web 服务
    ├── generate_openai.py    # 生图核心逻辑
    ├── openai_image_models.py
    ├── requirements.txt
    ├── config_openai.yaml.example
    ├── ui/                   # 前端页面
    ├── input/
    │   ├── backgrounds/      # 项目背景库
    │   └── objects/six_views/# 物品六视图参考图
    ├── profiles/             # 物品尺寸与提示词数据
    └── tools/
        └── build_object_profiles.py  # 由种子重建 object_profiles.json
```

运行后才会出现、且**默认不提交到 Git** 的内容：

| 路径 | 说明 |
|------|------|
| `output/` | 生成结果目录（见 `.gitignore`） |
| `程序/config_openai.yaml` | 本机密钥配置（由 example 复制而来） |

修改 `程序/profiles/object_profile_seeds.json` 后，在 `程序` 目录执行：

```bash
python tools/build_object_profiles.py
```

## 输出说明

每次运行在 `output/results/` 下创建日期目录（同日多次为 `日期_2`、`日期_3`…），典型内容：

- `生成图/`：合成结果图
- `metadata.json`：每张图的输入信息、费用；失败时含原因

## 命令行（可选）

也可不通过界面、直接调用生成脚本。示例见 [`程序/profiles/README.md`](程序/profiles/README.md)。

## 验证状态与兼容性

| 项 | 状态 | 依据 |
|----|------|------|
| 依赖列表与 `requirements.txt` 一致 | 已核对文件 | 仓库内 `程序/requirements.txt` |
| 首选端口 `8765`，占用后向后尝试 | 已核对代码 | `程序/start.py` 中 `choose_port`（向后最多约 20 个端口） |
| Windows 双击 `启动.bat` 打开界面 | 本机已验证 | 当前环境 Windows + Python 3.9.10 |
| macOS 双击 `启动.command` | 尚未在本文档作者环境验证 | 脚本存在；跨机兼容性未做矩阵测试 |
| 全量生图（含真实扣费 API 调用） | 未在本文档流程中验证 | 需要有效 API Key |
| 「支持所有 Windows / macOS」 | 不能据此承诺 | 仅表示提供了对应启动脚本 |

## 已知限制与常见问题

**已知限制**

- 仓库不包含 API Key；无密钥无法完成真实生图。
- 合成图用于数据增强，不能替代真实场景验证。
- Windows 控制台若直接在 bat 中写中文路径，可能因编码找不到文件；当前 `启动.bat` 已改为自动查找 `start.py`。

**常见问题**

- 双击启动后黑窗口一闪/提示按任意键：多为找不到脚本或 Python 报错，请阅读窗口原文后再关。
- 浏览器没自动打开：手动访问终端打印的 `http://127.0.0.1:端口`。
- 只有界面、生成失败：先检查 `程序/config_openai.yaml` 或环境变量密钥。

## 安全与数据使用注意

**密钥**

- 不要将 `config_openai.yaml`、`.env` 或含真实密钥的文件提交到仓库
- 密钥只保存在本机；界面不会回显完整 API Key

**合成数据（使用建议）**

- 合成图应与真实现场图像区分管理，避免混入未标注来源的训练集而不自知
- 用于训练前建议做质量抽检；模型效果仍需用独立真实/验证集评估
- 不宜仅凭合成数据断言模型在真实工业现场的识别能力

## 相关文档

| 文件 | 内容 |
|------|------|
| [`使用说明.md`](使用说明.md) | 启动、界面用法、结果目录 |
| [`程序/profiles/README.md`](程序/profiles/README.md) | 尺寸数据文件与重建命令 |
| [`程序/profiles/物品尺寸手册.md`](程序/profiles/物品尺寸手册.md) | 各物品毫米尺寸表 |
| [`程序/config_openai.yaml.example`](程序/config_openai.yaml.example) | API 与模型参数模板 |

版本与变更以 GitHub 仓库的 commit 历史为准；本文不单独维护版本号表。
