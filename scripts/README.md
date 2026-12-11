# RSS 主题部署

在装有 Docker 和 Docker Compose 插件的服务器上，从仓库根目录运行。

```bash
./deploy.sh jandan      # 仅部署煎蛋无聊图
./deploy.sh steam-news  # 仅部署 Steam 国区特惠
./deploy.sh all         # 依次部署所有主题
./deploy.sh --help      # 查看可部署主题
```

| 主题 | 本机 HTML 报告 | 本机 MCP | RSS 源 ID |
| --- | --- | --- | --- |
| [煎蛋无聊图](jandan/config/config.yaml) | `http://127.0.0.1:8081/` | `http://127.0.0.1:3334/mcp` | `jandan-top` |
| [Steam 国区特惠](steam-news/README.md) | `http://127.0.0.1:8080/` | `http://127.0.0.1:3333/mcp` | `steam-cn-specials` |

每个主题使用独立的 Compose 项目和数据卷，默认启动时抓取一次，之后每 30 分钟抓取。煎蛋直接从 RSSHub 读取热榜。公共实例可能返回 HTTP 403，可将煎蛋配置中该 RSS 源的 `url` 改为[自建 RSSHub](https://docs.rsshub.app/deploy/) 的 `/jandan/top` 地址，再部署煎蛋主题。

单主题命令只启动或更新指定主题。之前已启动的其他主题会继续按各自的周期抓取。

单独部署时可以传环境文件，例如 `./deploy.sh jandan /path/to/jandan.env`。部署全部时可以传目录，例如 `./deploy.sh all /path/to/envs`，目录中需有 `jandan.env`、`steam-news.env` 等与各主题同名的文件。可以在文件里设置 `WEBSERVER_PORT`、`MCP_PORT` 和 `CRON_SCHEDULE`。两个主题的宿主机端口需各自独立，宿主机已导出的同名变量会优先于文件中的端口设置。
