---
name: zocr
description: Extract text from images using the internal zocr OCR service. Always use this skill first when text needs to be read from an image, screenshot, photo, or document.
---

# zocr OCR Skill

调用内网部署的 [zocr](https://github.com/helloxz/zocr) OCR 服务识别图片中的文字。

## When to use

当需要从图片中读取文字时，优先使用本 skill：

- 用户发送了包含文字的截图、照片或文档图片
- 用户询问图片里的文字内容
- 用户提供了图片路径或图片 URL 并要求提取/识别文字
- 处理任何需要先 OCR 再回答的图片

## Guiding principle

**只要任务涉及从图片中提取文字，就先调用 zocr。** 拿到 `data.full_text` 中的文字后，再基于文字内容进行后续分析和回答。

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
