---
name: zocr
description: Call the internal zocr OCR service to extract text from images. Use when the user asks to OCR an image, recognize text from a picture, extract text via zocr, or process image files with the zocr service.
---

# zocr OCR Skill

调用内网部署的 [zocr](https://github.com/helloxz/zocr) OCR 服务识别图片中的文字。

## When to use

当用户出现以下意图时触发本 skill：

- "识别这张图片里的文字"
- "用 zocr 识别 ..."
- "OCR 这个文件"
- "提取图片中的文本"
- 用户提供了图片路径或图片 URL 并要求文字识别

## Configuration

通过环境变量配置服务地址和认证：

| 变量 | 说明 | 默认值 |
|------|------|--------|
| `ZOCR_BASE_URL` | zocr 服务地址 | `http://localhost:5080` |
| `ZOCR_TOKEN` | Bearer Token（未启用认证时可为空） | 空 |
| `ZOCR_MAX_FILE_SIZE` | 最大文件大小（字节） | `10485760`（10MB） |

在 Claude Code 中，可在 `~/.claude/settings.json` 的 `env` 段设置；如果已通过系统环境变量或 Docker 配置，则无需重复设置。

## Usage

使用本 skill 目录下的 helper script：

```bash
bash "$CLAUDE_SKILL_DIR/scripts/zocr.sh" <command> [args]
```

### 1. 健康检查

```bash
bash "$CLAUDE_SKILL_DIR/scripts/zocr.sh" health
```

### 2. 识别本地图片

```bash
bash "$CLAUDE_SKILL_DIR/scripts/zocr.sh" upload /path/to/image.png
```

支持格式：`jpg`、`jpeg`、`png`、`bmp`、`webp`。

### 3. 识别图片 URL

```bash
bash "$CLAUDE_SKILL_DIR/scripts/zocr.sh" url "https://example.com/image.jpg"
```

## Response format

服务返回统一 JSON 结构：

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "texts": ["文字行1", "文字行2"],
    "scores": [0.99, 0.95],
    "boxes": [[[x1,y1], [x2,y2], [x3,y3], [x4,y4]], ...],
    "full_text": "文字行1\n文字行2"
  }
}
```

向用户展示结果时，优先使用 `data.full_text`；需要逐行置信度或位置信息时，使用 `data.texts`、`data.scores`、`data.boxes`。

## Workflow

1. 确认用户想识别的图片来源（本地文件路径或 URL）。
2. 调用对应脚本获取识别结果。
3. 将 `data.full_text` 或整理后的文字内容返回给用户。
4. 如果识别失败，根据返回的 `msg` 和 HTTP 状态帮助用户排查。

## Troubleshooting

- **连接失败**：检查 Docker 容器是否运行、`ZOCR_BASE_URL` 是否正确。
- **401/403 认证失败**：确认 `ZOCR_TOKEN` 已设置且与容器内 `ZOCR_TOKEN` 一致。
- **400 不支持的图片格式**：确认文件后缀为 jpg/jpeg/png/bmp/webp 之一。
- **400 文件过大**：图片超过 `ZOCR_MAX_FILE_SIZE`，可压缩后重试。
- **500 OCR 识别失败**：可能是模型加载问题，检查容器日志。
