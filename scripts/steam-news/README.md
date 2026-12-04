# Steam 国区特惠

从仓库根目录运行 `./deploy.sh steam-news`。服务器需要 Docker 和 Docker Compose 插件，并能访问 Steam 商店及构建所需的镜像和依赖源。

- [config/config.yaml](config/config.yaml) 已填入试跑用的 RSS 源 ID `steam-cn-specials` 和容器内地址 `http://steam-rss:8000/steam.xml`。RSS 服务每次收到抓取请求都会读取 [Steam 国区精选特惠](https://store.steampowered.com/api/featuredcategories?cc=cn&l=schinese)，生成带折扣价、原价和北京时间截止时间的条目。数据范围是商店精选特惠。
- 默认每 30 分钟抓取一次，启动时立即抓取。HTML 报告默认在宿主机 `http://127.0.0.1:8080/`，MCP 默认在 `http://127.0.0.1:3333/mcp`。历史数据保存在该主题独立的 Docker 卷内。
- 如需修改端口或周期，可复制 `docker/.env` 到仓库外，修改 `WEBSERVER_PORT`、`MCP_PORT` 或 `CRON_SCHEDULE`，再运行 `./deploy.sh steam-news /绝对路径/steam-news.env`。
- 同机部署 QQ Bot 时，在它的 `init.config` 中设 `TRENDRADAR_MCP_URL=http://127.0.0.1:3333/mcp` 和 `TRENDRADAR_RSS_FEED=steam-cn-specials`，然后重启机器人，通过 `/sgn` 读取近期抓取的条目。此主题配置默认关闭 LLM 和通知。
