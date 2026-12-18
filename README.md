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

- Windows 或 macOS
- Python 3（建议 3.9+）
- 可用的 OpenAI API Key（或兼容接口；密钥需自行配置，**不会**随仓库分发）

## 快速开始

### 1. 安装依赖

```bash
pip install -r 程序/requirements.txt
```

主要依赖：`requests`、`PyYAML`、`Pillow`。

### 2. 配置 API 密钥

```bash
# 在「程序」目录下复制模板
copy 程序\config_openai.yaml.example 程序\config_openai.yaml   # Windows
# cp 程序/config_openai.yaml.example 程序/config_openai.yaml   # macOS / Linux
```

编辑 `程序/config_openai.yaml`，填写 `api_key`（也可在界面「API 配置」中保存）。  
该文件已被 `.gitignore` 忽略，请勿把真实密钥提交到 Git。

也可改用环境变量 `OPENAI_API_KEY`（生成时优先使用环境变量）。

### 3. 启动界面

| 系统 | 操作 |
|------|------|
| Windows | 双击根目录 `启动.bat` |
| macOS | 双击根目录 `启动.command` |

浏览器会打开本地界面（默认 `http://127.0.0.1:8765`；端口占用时自动顺延）。  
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

```
.
├── README.md                 # 本说明
├── 使用说明.md               # 操作细则
├── 启动.bat / 启动.command   # 一键启动
├── output/                   # 生成结果（本地产生，已忽略）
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

## 安全注意

- 不要将 `config_openai.yaml`、`.env` 或含真实密钥的文件提交到仓库
- 密钥只保存在本机；界面不会回显完整 API Key

## 相关文档

| 文件 | 内容 |
|------|------|
| [`使用说明.md`](使用说明.md) | 启动、界面用法、结果目录 |
| [`程序/profiles/README.md`](程序/profiles/README.md) | 尺寸数据文件与重建命令 |
| [`程序/profiles/物品尺寸手册.md`](程序/profiles/物品尺寸手册.md) | 各物品毫米尺寸表 |
| [`程序/config_openai.yaml.example`](程序/config_openai.yaml.example) | API 与模型参数模板 |
