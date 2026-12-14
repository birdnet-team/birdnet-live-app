# BirdNET Live 隐私政策

**最后更新：** 2026 年 12 月 8 日

本隐私政策适用于 **BirdNET Live**（以下简称“**本应用**”）。本应用由 **BirdNET-Team**（以下简称“**开发者**”或“**我们**”）开发并提供。

## 应用与开发者信息

| | |
|---|---|
| **应用名称** | BirdNET Live |
| **开发者名称** | BirdNET-Team |
| **问题与请求** | [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) |
| **数据控制者** | Technische Universität Chemnitz, Straße der Nationen 62, 09111 Chemnitz, 德国 |
| **TU Chemnitz 数据保护官** | [datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de) · [tu-chemnitz.de/rektorat/dsb](https://www.tu-chemnitz.de/rektorat/dsb/) |

BirdNET Live 由 BirdNET-Team 开发；根据 GDPR，数据控制者为 Technische Universität Chemnitz。有关本政策的问题以及与您的数据相关的请求，请发送至上方的团队邮箱，团队会阅读并回复。您也可以直接联系 TU Chemnitz 的数据保护官。

## 设备端处理

所有音频分析和鸟类物种识别**完全在您的设备上**完成。应用使用两个在本地运行的神经网络模型：

- **BirdNET+ 音频分类器** —— 分析麦克风音频以识别鸟类物种。
- **BirdNET 地理模型** —— 预测在您所处的位置和季节可能出现哪些物种。

任何音频数据都不会被传输到外部服务器。

## 个人信息处理

BirdNET-Team 不运营本应用的后端服务器，也不会通过 BirdNET Live 接收您的录音、位置、Session 数据或其他个人信息。本应用不设用户账号，不含广告、分析统计、追踪或遥测。但本应用会在您的设备上处理音频和位置；仅当您开启可选的联网功能时，才会将**外部资源**一节所述信息直接发送给列明的第三方服务提供商；或者，仅当您自行添加了上传目标并选择上传时，才会将**上传目标**一节所述的 Session 数据直接发送到项目组织者的服务器。

### 存储在您设备本地的数据：

| 数据类型 | 用途 | 存储位置 |
|-----------|---------|---------|
| 音频录音 | 鸟类识别、播放、导出 | 本地文件 |
| 检测结果 | 物种、置信度、时间戳 | 本地 JSON Session 文件 |
| GPS 坐标 | 为检测添加地理标记、Survey 轨迹、地理模型预测 | 本地 JSON Session 文件 |
| Session 元数据 | Session 历史、复核、导出 | 本地 JSON Session 文件 |
| 天气快照（可选） | 开启**允许天气查询**时，每个 Session 记录一次气温、降水、风力、云量和天气代码 | 本地 JSON Session 文件 |
| 应用设置 | 用户偏好 | SharedPreferences |

BirdNET Live 不包含在 Android 云备份中。在 iOS 上，如果您使用 iCloud 云备份，这些本地数据会包含在其中。

### 内置离线数据

物种图片、描述和分类数据均**内置于应用中**，从本地资源加载。获取物种信息不会发起任何网络请求。

## 外部资源

应用可能访问以下外部资源。每项资源都由**设置 → 隐私**下的独立开关控制，且在全新安装时**三项全部默认关闭**。在您主动开启之前，没有任何数据会离开您的设备。

| 资源 | 用途 | 由何控制 | 每次请求发送的内容 |
|----------|---------|----------|----------------------|
| 地图瓦片（OpenStreetMap Foundation） | 位置选择器、Survey 实时地图和 Session 地图的底图 | **设置 → 隐私 → 允许地图瓦片** | 瓦片坐标 `(z, x, y)`、联网过程中产生的您的 IP 地址，以及 BirdNET Live 的 user-agent 字符串 |
| 反向地理编码（OpenStreetMap Foundation 的 Nominatim） | 将 GPS 坐标解析为可读地名（例如“德国柏林”）以便在 Session 中显示 | **设置 → 隐私 → 允许地名查询** | 该 Session 的经纬度、联网过程中产生的您的 IP 地址，以及 BirdNET Live 的 user-agent 字符串 |
| 天气快照（OpenMeteo GmbH） | 一次性获取录音坐标和结束时间处的当地天气状况（气温、降水、风力、云量、WMO 天气代码） | **设置 → 隐私 → 允许天气查询** | 该 Session 的经纬度和结束时间、联网过程中产生的您的 IP 地址，以及 BirdNET Live 的 user-agent 字符串 |

地图瓦片请求是向 `tile.openstreetmap.org` 发起的 HTTPS GET 请求。瓦片坐标可表明您查看的地图区域。与任何直接联网请求一样，该请求也会向服务提供商暴露您的 IP 地址。

反向地理编码请求会通过 HTTPS 将该 Session 的经纬度发送至 `nominatim.openstreetmap.org`，并按 [Nominatim 使用政策](https://operations.osmfoundation.org/policies/nominatim/)的要求附带 BirdNET Live 的 user-agent 字符串。解析出的地名会与该 Session 一起保存在本地，因此每个 Session 只会进行一次地理编码。若 Session 没有 GPS 坐标或设备处于离线状态，则不会发起请求。

天气请求会通过 HTTPS 将该 Session 的经纬度和结束时间戳发送至 `api.open-meteo.com`，并附带 BirdNET Live 的 user-agent 字符串。[Open-Meteo](https://open-meteo.com/) 是免费服务，无需账号或 API 密钥。返回的天气快照会与该 Session 一起保存在本地，同时也会写入 JSON 导出文件、每个 Session 的 `metadata.json` 区块以及 HTML 报告。

地名和天气请求发送的坐标会四舍五入到小数点后两位（约 1 公里）；精确位置保留在您的设备上。

**第三方处理与留存：** BirdNET-Team 不运营这些服务，也不会接收相关请求数据。OpenStreetMap Foundation 可依据其[隐私政策](https://osmfoundation.org/wiki/Privacy_Policy)处理网络访问数据和请求详情。Open-Meteo 表示，其免费 API 的服务器日志可能包含 IP 地址和地理坐标，并会在 90 天后删除；请参阅其[条款与隐私说明](https://open-meteo.com/en/terms)。这些提供商可能在您所在国家或地区以外处理数据。返回的地名和天气快照保存在设备本地的 Session 记录中，只有在您主动创建导出文件时才会进入导出内容。

**撤销授权：** 您可以随时在**设置 → 隐私**中停用这三项服务中的任意一项。已保存在本地的地名和天气快照仍会附着在采集它们的 Session 上；如需删除这些历史数据，请在 Session 列表中删除相应 Session，或使用**设置 → 危险操作 → 清除所有数据**。

**不会发起其他任何网络请求。** 本应用可完全离线使用。另外，您主动在浏览器中打开的内容（包括外部链接和导出的 HTML 报告）可能会发起浏览器请求，详见下文。

## 外部链接

BirdNET Live 包含一些您可以选择打开的第三方网站链接 —— 例如物种的 **eBird**、**iNaturalist** 和**维基百科**页面，物种视图中的*“在 eBird 上聆听该物种”*音频链接，以及**关于**界面中指向 BirdNET 项目网站、源代码、用户指南和捐助页面的链接。会离开应用的链接都标有外部链接图标（↗），便于您在点击前识别。

链接仅被显示时不会发送任何数据，也绝不会自动打开任何外部链接 —— 只有在您点击时浏览器才会启动。点击后，链接会在您设备的默认浏览器中打开，您将离开 BirdNET Live。目标网站由第三方运营，受**其自身**的隐私政策和条款约束，而非本政策。这类网站可能会独立收集有关您访问的信息 —— 例如您的 IP 地址、设备或浏览器详情，以及您与其页面的交互方式 —— 并可能设置自己的 Cookie。我们无法控制外部网站的内容和数据处理方式，也不对此负责；请自行查阅各网站的隐私政策。

## GPS 与位置

应用将 GPS 位置用于：

- **物种筛选** —— 预测在您所在位置可能出现哪些物种。
- **Survey 模式** —— 记录 GPS 轨迹并沿样线为检测添加地理标记。
- **Point Count 模式** —— 标记观察地点。

GPS 数据保存在本地，仅当您主动分享或导出 Session 时才会包含在导出文件中。使用位置需要您的授权，并可随时通过系统设置撤销。

如果您允许始终访问位置信息，应用在 Survey 期间也会在屏幕关闭或后台运行时记录您的位置。该轨迹与其他所有位置数据一样保存在本地。

## 数据导出

您可以将 Session 数据导出为多种格式（Raven Selection Table、CSV、JSON、GPX），并可在**设置 → 导出与同步 → 格式**中同时勾选任意组合；所选格式会与音频片段以及可选的独立 HTML 报告一起打包进同一个 ZIP 文件。导出文件在本地生成，通过系统分享面板分享。应用不会将导出数据上传到任何服务器，但您自行添加的上传目标除外（见下文）。导出和上传的内容还会注明设备型号、操作系统版本和应用版本。

HTML 报告在浏览器中打开时不会连接任何服务器。它会先询问；只有在同意之后，才会从 `birdnet.cornell.edu` 加载物种图片；如果报告包含地图，还会从 `unpkg.com` 加载地图库，并从 `tile.openstreetmap.org` 加载地图瓦片。此时这些服务会获知打开报告者的 IP 地址，BirdNET 服务器还会获知报告中显示的物种。浏览器可以记住这一选择，供之后的报告使用。没有网络连接时，报告不显示图片和地图。

## 上传目标

在**设置 → 导出与同步 → 上传目标**下，您可以添加某个项目的 WebDAV 文件夹，通常是项目组织者以链接或 二维码形式分享给您的 Nextcloud File Drop。在您添加目标并随后在分享对话框中勾选它，或为 ARU Session 开启自动上传之前，不会上传任何内容。上传通过 HTTPS 直接从您的设备发送到组织者的服务器。BirdNET-Team 不在中间运营任何服务器，也不会接收任何内容。

一次上传包含与分享相同的内容：该 Session 的 JSON 记录（检测、时间、坐标，以及已设置的观察者姓名和地点名称）、您勾选的任何音频、表格和报告、您设备的上传 ID，以及您输入的参与者标识（如有）。目标的凭据保存在设备钥匙串中。

目标由项目组织者运营，而非 BirdNET-Team，并遵循组织者自身的隐私和安全规则。请向组织者询问谁可以读取数据以及数据保留多久。您对自己上传的内容负责：请不要发送您认为私密或保密的数据，或您无权传递的数据。本应用绝不会从目标下载或删除任何内容，在您的设备上删除 Session 也不会移除已上传的副本。

## 数据删除

单个 Session 及其录音可在 Session 列表中删除。若要在应用内清除 BirdNET Live 的本地 Session、录音、语音备忘、自定义物种列表、偏好设置和缓存，请使用**设置 → 危险操作 → 清除所有数据**。您也可以在操作系统设置中清除 BirdNET Live 的应用存储，或直接卸载本应用。

## 法律依据与您的权利

BirdNET-Team 不会通过本应用接收任何个人数据，因此没有可供查阅、更正或删除的关于您的信息；数据保留在您的设备上，由您自行掌控。**外部资源**中所述的可选查询以及向上传目标的上传，仅在您同意的情况下进行（GDPR 第 6 条第 1 款 (a) 项）。您可以随时关闭相应功能或移除上传目标以撤回同意；撤回不影响此前的处理。

根据 GDPR，您享有查阅、更正、删除、限制处理、数据可携带以及反对的权利。如需行使这些权利，请写信至团队邮箱；您也可以联系数据保护官。对于已发送给第三方服务或上传目标的数据，请联系该服务提供方或项目组织者。您还可以向数据保护监管机构投诉，例如[萨克森州数据保护与透明事务专员](https://www.datenschutz.sachsen.de/)。

## 联系方式

问题与请求：[ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) · TU Chemnitz 数据保护官：[datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de)
