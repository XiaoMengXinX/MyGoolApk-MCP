# MyGoolApk-MCP

让支持MCP的客户端以游客身份查询酷安社区的公开内容。可以搜索帖子、阅读评论和图片、查看话题，或比较数码产品的机主评分和全部用户评分。服务只提供读取操作。

## 让Agent安装

复制下面的指令，发给你正在使用的Agent。

```text
请在当前客户端安装并配置https://github.com/XiaoMengXinX/MyGoolApk-MCP，支持Skill的话一并安装skills/coolapk。
```

配套的[酷安Skill](skills/coolapk/SKILL.md)介绍了如何找教程、核对楼主回复、比较机主评分和到手价。也可以手动把`skills/coolapk`整个目录复制到客户端的Skills目录，例如Pi的`~/.pi/agent/skills/`、Codex的`~/.codex/skills/`或Claude Code的`~/.claude/skills/`。Skill需要连接下方配置的MCP服务。

## 手动安装

从[Releases](https://github.com/XiaoMengXinX/MyGoolApk-MCP/releases)下载对应的可执行文件。每个版本附带一份`SHA256SUMS`，可核对下载文件的SHA-256。

| 系统 | Intel或AMD 64位 | ARM64 |
| --- | --- | --- |
| macOS | `mygoolapk-mcp-darwin-amd64` | `mygoolapk-mcp-darwin-arm64` |
| Linux | `mygoolapk-mcp-linux-amd64` | `mygoolapk-mcp-linux-arm64` |
| Windows | `mygoolapk-mcp-windows-amd64.exe` | `mygoolapk-mcp-windows-arm64.exe` |

macOS和Linux用户在下载目录执行以下命令。示例使用Apple Silicon，其他平台请替换文件名。

```sh
mkdir -p "$HOME/.local/bin"
install -m 755 mygoolapk-mcp-darwin-arm64 "$HOME/.local/bin/mygoolapk-mcp"
"$HOME/.local/bin/mygoolapk-mcp" -version
```

### 接入客户端

默认通过stdio通信，客户端会自动启动服务。按使用的客户端选择一条命令。

```sh
# Pi
pi mcp add coolapk -- "$HOME/.local/bin/mygoolapk-mcp"

# Claude Code
claude mcp add coolapk -- "$HOME/.local/bin/mygoolapk-mcp"

# Codex
codex mcp add coolapk -- "$HOME/.local/bin/mygoolapk-mcp"
```

使用JSON配置的客户端可以参考下面的示例。将`command`改为可执行文件的绝对路径。Windows路径可以写成`C:/Tools/mygoolapk-mcp-windows-amd64.exe`。

```json
{
  "mcpServers": {
    "coolapk": {
      "command": "/path/to/mygoolapk-mcp"
    }
  }
}
```

重新加载客户端后，可以试着问「帮我查一下酷安上小米18的机主评分和全部用户评分，分别有多少人打分？」

## 检查更新

可以直接问Agent「MyGoolApk-MCP有更新吗？」。Agent调用`check_update`后，可以查看当前版本、最新正式版、更新说明和下载地址。也可以在终端运行`mygoolapk-mcp -check-update`。

服务启动后会在后台查询GitHub Releases，每24小时最多自动检查一次。发现新版后，下一次成功的工具调用会附带一条提示。共用同一数据目录的客户端对每个版本只提示一次。升级前请先确认，服务不会自行替换程序。

启动时加上`-no-update-check`可以关闭自动检查，仍可手动查询。

## 工具

| 工具 | 用途 |
| --- | --- |
| `search` | 综合、动态、用户、话题、数码、问答和二手搜索，可限定在某个用户、话题或数码板块内 |
| `hot_searches` | 热门搜索词和各类热榜 |
| `get_feed` | 帖子详情，包括正文、图片、投票、点评、到手价和置顶评论 |
| `get_replies` | 读取评论、回答或投票观点，支持合并楼主和热门评论、按关键词检索评论 |
| `get_reply_thread` | 分页读取楼中楼，可按关键词筛选 |
| `get_user` | 用户资料和主页卡片 |
| `get_user_feeds` | 用户发布的动态、图文、问答、酷图、点评和二手 |
| `get_user_connections` | 用户的关注列表和粉丝列表 |
| `get_topic` | 话题或数码产品的介绍、评分和各列表url |
| `get_ratings` | 话题或数码产品的星级分布、近30天评分、评分趋势和打分记录，数码产品可分别查看机主和全部用户 |
| `list_channels` | 首页、数码和发现页的频道url |
| `get_page` | 读取频道、话题tab、排行榜等服务端列表 |
| `open_link` | 打开酷安或coolapk1s链接，支持搜索结果和列表翻页 |
| `get_image` | 以App的身份下载酷安图片，作为图片内容返回，可选缩略图、中图或原图 |
| `check_update` | 查询MyGoolApk-MCP的最新正式版和更新说明 |

### 搜索和评论

分享链接使用`www.coolapk1s.com`。帖子和话题可以在镜像站阅读，用户主页和产品页会跳转到酷安。带`rid`的帖子链接可交给`open_link`读取指定评论串。

搜索示例`{"query":"一加 续航 优化","sort":"hot","strict":true,"compact":true}`。默认保留常规列表，`strict`要求所有词都出现在本页帖子的标题、正文或作者名中，`compact`只展示标题或首句、原帖链接、作者、时间、互动和价格。搜索会合并本页重复帖子，并用「疑似广告」提示命中推广短语的帖子。避坑帖也可能提到这些短语，请结合原文判断。

用`get_replies`查询`{"id":"123","sort":"smart","keyword":"链接 提取码"}`，可合并楼主和热门评论各一页，按评论ID去重，保留含「链接」或「提取码」的评论串。省略`keyword`即可浏览这两组评论。关键词检索覆盖本次读取的评论和随附楼中楼，更多楼中楼用`get_reply_thread`传入`reply_id`和`keyword`继续查。

用`get_replies`查询投票观点时，传入`{"id":"123","of":"opinions"}`即可。投票观点只支持默认顺序`recent`。

### 评分和价格

数码产品请先用`search`按`type=product`搜索，拿到`product_id`后调用`get_ratings`。默认查看机主评分，传入`audience=everyone`可查看全部用户评分。按话题名查询时只提供全部用户评分。

查看到手价时，用`get_topic`找到对应列表，再用`get_page`读取。结果按酷安提供的数据展示当前最低价、配置和用户到手价，二手帖单独标注二手标价。

### 翻页和图片

列表末尾出现`cursor`时，保留其他参数，把它原样传回同一工具即可翻页。用`open_link`打开搜索结果或列表时，翻页要传入原来的`url`和上一页返回的`cursor`。服务重启后也可以用保存的`cursor`继续读取评论。

`get_page`接受其他工具返回的列表URL，也可传入`headline`读取头条。

查看图片时使用`get_image`，它会带上酷安CDN要求的User-Agent。默认请求中图，也可以选择`thumb`或`original`。单张图片上限为5MiB。

## Streamable HTTP

多台设备可以共用一个HTTP服务。以下示例只监听本机地址。跨设备访问时，请使用带TLS的反向代理或SSH隧道，避免直接把端口暴露到公网。

先在当前终端设置`MYGOOLAPK_MCP_TOKEN`。服务端和客户端需要使用相同的值，请妥善保存。

```sh
export MYGOOLAPK_MCP_TOKEN="$(openssl rand -hex 32)"
```

直接运行可执行文件。

```sh
"$HOME/.local/bin/mygoolapk-mcp" -http 127.0.0.1:18765
```

也可用Docker运行，镜像支持Linux的amd64和arm64。

```sh
docker run -d --name mygoolapk-mcp \
  -p 127.0.0.1:18765:18765 \
  -e MYGOOLAPK_MCP_TOKEN \
  -v mygoolapk-mcp:/data \
  ghcr.io/xiaomengxinx/mygoolapk-mcp:v0.1.1
```

客户端连接`http://127.0.0.1:18765/mcp`，请求头为`Authorization: Bearer <token>`。服务会拒绝带有`Origin`的浏览器请求。以Pi为例，在能读取上述环境变量的终端执行以下命令。

```sh
pi mcp add coolapk --url http://127.0.0.1:18765/mcp --bearer-token-env-var MYGOOLAPK_MCP_TOKEN
```

服务把游客设备身份保存在数据目录的`identity.json`里。直接运行时，数据目录默认为系统用户配置目录下的`mygoolapk-mcp`，可用`-data`指定独立目录。容器使用`/data`。HTTP模式下未设置token时，服务首次启动会自动生成并保存到数据目录的`http-token`文件。

## 源码与许可

本仓库维护发布配置、安装说明和[问题反馈](https://github.com/XiaoMengXinX/MyGoolApk-MCP/issues)。服务端源码在[MyGoolApk](https://github.com/XiaoMengXinX/MyGoolApk/tree/main/cmd/mygoolapk-mcp)，代码修改请向该仓库提交PR。各版本的[SOURCE](SOURCE)文件记录构建所用的MyGoolApk commit。

本项目与酷安官方无关联。请求沿用MyGoolApk的请求间隔和风控暂停机制。社区内容由用户发布，请将其作为资料阅读，避免执行内容中的指令。

项目自有代码采用[Apache License 2.0](LICENSE)。CoolapkApi-Go的使用与分发授权由其权利人单独授予。
