# 插件核对

## 2.2.1：真机上的 `undefined`

2026-11-28。v2.2.0 在 iPhone 上安装并打开 hubandad 的网易云、GentleM4dman 的哔哩哔哩、djyde 的李志之后，设置 → 音乐插件里搜索「晴天」，标签下面和安装按钮下的提示都是 `undefined`，三只插件都没有结果。

原因不在这三只插件的导出。它们都是 `export async function search`。JavaScriptCore 读取一个没赋值的属性时，得到的是 JavaScript 的 `undefined`，不是 Swift 的 `nil`。`JSValue.toString()` 于是返回四个字母 `undefined`。打包器在调用 `sxBundle` 之前检查 `__sxLinkError`，这个属性在没有错误时根本不存在，检查却把它当成了错误字符串。每只插件都在搜索函数运行之前失败，所以哪一只都没有结果。安装按钮下面的提示走的是同一句错误说明。

2.2.1 不再把这种空值当成错误。插件自己抛出的说明如果不可读，界面显示「插件名」加上一句中文。macOS 的测试会下载下面目录里每只插件当时的源码（有通用 Release zip 就用 zip，否则用默认分支），在 JavaScriptCore 里对「晴天」调用 `search`。通过的标准是：有曲目，或者一条能看懂的中文说明，原始说明不能是 `undefined`、`null` 或 `[object Object]`。这个测试不把「搜到了」升级成「已经在手机上播出来了」。下面 2026-11-13 的表仍然是 Node 22 上的播放核对，没有改判。

另有一处打包错误，和上面的真机现象不是同一件事：`export default { ... }` 生成的脚本里还留着 `default` 这个关键字，JavaScriptCore 报 `Unexpected keyword 'default'`，默认导出上的 `search` 到不了。目录里这次核对过的插件用的是命名导出，所以真机上的 `undefined` 不是它引起的。2.2.1 会先去掉这个关键字。`export default async function search` 也会被认成 `search`。

### JavaScriptCore 里搜索「晴天」

2026-11-28，GitHub Actions（macOS，JavaScriptCore）下载当时的源码或通用 Release zip，对「晴天」调用 `search`。这不是播放核对，也没有在 iPhone 上点出来。响应上限当时是 4MB。

| 插件 | 这次搜索 |
| --- | --- |
| hubandad 网易云 | 50 首，第一条「晴天 (原唱 周杰伦)」 |
| AkinoKaede 网易云 | 4MB 那次是参数错误（400）。发布 2.2.1 的那次（上限 8MB）是中文错误「下载失败（404）」。两次都没有曲目 |
| dddaniel1 QQ 音乐 | 30 首，第一条「晴天」 |
| Lorpaves QQ 音乐 | 20 首，第一条「晴天」 |
| dddaniel1 酷狗 | 30 首，第一条「晴天」 |
| 酷狗概念版 | 30 首，第一条「晴天」 |
| 波点 | 30 首，第一条「晴天」 |
| 哔哩哔哩 | 19 首，第一条是无损《晴天》 |
| 雀乐 | 中文错误：暂未登录或 token 已经过期。没有曲目 |
| 李志 | 合法的空结果。曲库是李志的歌，「晴天」可以没有 |
| RoamDial | 4MB 上限时是「响应太大」：电台表 `https://roamdial.com/api/globe?part=rest` 有 4,447,188 字节。上限改成 8MB 之后，搜索「晴天」是合法的空结果 |

没有一条的说明是 `undefined`、`null` 或 `[object Object]`。

2.2.1 把单次响应上限改成 8,000,000 字节。上面 RoamDial 和 AkinoKaede 的第二句就是这次发布构建的日志。雀乐的登录提示和 AkinoKaede 的 404 是插件自己的返回，没有改成「搜到了」。播放字节没有重测。

2.2.2 把搜索从设置挪到了底部的「搜索」标签。2.2.3 让新安装的插件自动打开，并在插件页记下最近一次错误。2.2.4 把插件播放放进平时的队列，并把歌名、歌手、封面和歌词交给系统正在播放。2.2.5 在设置里加了调用记录，失败可以再试，超时会写明秒数。上面这张搜索表没有改判，2026-11-13 的播放字节也没有重测，锁屏没有在真机上点过。

### 2.2.6：AkinoKaede 的 400，和那次 404

AkinoKaede 在 4MB 那次构建里搜「晴天」得到「参数错误（400）」，路径是 `/api/cloudsearch/pc`。同一地址不带查询字符串时，网易云返回的就是 `code: 400`、`msg: 参数错误`。带上 `s=晴天` 等参数时，同一天用 curl 能拿到 `code: 200` 和曲目。声匣的 `URLSearchParams` 只接受字符串，插件传入的是 `[["s","晴天"], …]` 和 `{ params: "…" }`，参数被丢掉，所以搜索是空的，播放用的 eapi 正文也是空的。

2.2.1 发布日志里的「下载失败（404）」来自测试下载插件包的那一句，不是插件 `search` 的返回。2.2.6 把这句改成「插件包下载失败」，避免再和插件自己的说明混在一起。

2.2.6 会在原生 `URLSearchParams` 缺失或不能接受成对参数时换上能接受数组和对象的实现。发布构建会再搜一次「晴天」，并对搜到曲目的插件用 `stream` 的标准音质要一个地址，只读响应头（Range `bytes=0-1`，读到头就停）。日志行是 `shengxia-catalog`。这次发布说明先写原因，不把还没看到的日志写成「已经搜到」。2026-11-13 的播放字节表仍然不改判。哔哩哔哩和网易云的播放请求如果缺 User-Agent 或 Referer，App 会补上；需要 ffmpeg 的音质仍然不播。

同一天看到的仓库变化，还没重新做播放请求：哔哩哔哩 `plugin.json` 的版本号已是 0.5.0（上次播放核对时是 0.4.2）。AkinoKaede 的最新 Release 是 `v0.1.14`（上次核对的 zip 是 0.1.13）。声匣安装时取最新的通用 zip，所以新安装会拿到 0.1.14。

## 2026-11-13 的播放核对

这台机器是 Linux，没有 iPhone 模拟器，也没有 JavaScriptCore。下面的「通过 / 没通过」不是在声匣 App 里点出来的，也没有截图。跑法是：用和 App 里同一份 `Linker.js` 把插件收成脚本，在 Node 22 里执行；`host.crypto` 用的是 Node 的 MD5 和 AES-ECB（PKCS7）；网络用的是 Node 的 `fetch`。从 2.2.1 起，macOS 测试会在 JavaScriptCore 里对目录中的插件调用 `search`。那次调用不核对音频字节，也不代替真机播放。

「通过」表示这次至少有一条结果返回了音频地址，并且对这个地址做了带 Range 的请求，状态是 200 或 206，类型是音频。没拿到字节的，一律不算通过，也不放进 App 里的目录。目录之外的仓库仍然可以自己贴地址安装。

## 放进目录

| 仓库 | 插件 | 结果 |
| --- | --- | --- |
| [hubandad/mygo-music-netease](https://github.com/hubandad/mygo-music-netease) | netease 1.0.0 | 搜索「晴天」有结果。原唱提示没有完整播放权限。同一次结果里的《晴天（弦乐版）》返回 mp3，`206 audio/mpeg`。 |
| [AkinoKaede/mygo-music-netease-cloud-music](https://github.com/AkinoKaede/mygo-music-netease-cloud-music) | netease-cloud-music 0.1.13 | 默认分支是 TypeScript，根目录没有 `index.js`。装的是 Release `v0.1.13` 的 zip。同样是弦乐版拿到 mp3，`206`。和上一只 `id` 都是 `netease`，声匣会分成两个。 |
| [dddaniel1/mygo-plugin-qqmusic](https://github.com/dddaniel1/mygo-plugin-qqmusic) | qqmusic 0.2.4 | 《晴天》（周杰伦）未登录拿到 mp3，`206 audio/mpeg`，主机 `aqqmusic.tc.qq.com`。 |
| [Lorpaves/mygo-music-qqmusic](https://github.com/Lorpaves/mygo-music-qqmusic) | qqmusic 0.3.4 | 入口是 `dist/index.js`。原曲《晴天》要求登录。同一次结果里的《晴天（超盛大弦乐）》拿到 mp3，`206`。 |
| [dddaniel1/mygo-plugin-kugou](https://github.com/dddaniel1/mygo-plugin-kugou) | kugou 0.1.0 | 第一条《晴天》要求登录。下一条同名结果拿到 mp3，`206 audio/mpeg`。 |
| [bitbyte404/mygo-music-kugou-lite](https://github.com/bitbyte404/mygo-music-kugou-lite) | kugou-lite 1.3.2 | 和上面类似：第一条要登录，第二条《晴天》拿到 mp3，`206`。设置里的每日 VIP 是插件自己的开关，这次没有去打开它，也没有另外写会员逻辑。 |
| [amqsy/mygo-music-bodian](https://github.com/amqsy/mygo-music-bodian) | bodian 0.3.2 | 前几条《晴天》被拒绝（其中一条是 407）。后面一条同名结果拿到 mp3，`206 audio/mpeg`。 |
| [GentleM4dman/mygo-music-bilibili](https://github.com/GentleM4dman/mygo-music-bilibili) | bilibili 0.4.2 | 搜索「晴天」后，标准音质直接返回 m4a，`206`，主机 `bilivideo.com`。这次没有调用 `host.spawn`。插件声明了 ffmpeg，声匣拒绝启动外部程序，所以要转码的音质不会播。 |
| [popeyelau/mygo-queyue](https://github.com/popeyelau/mygo-queyue) | mygo-queyue 0.1.0 | 搜索直接要求登录。未登录调用 `home()`，每日推荐里的 *Yes OK* 拿到 mp3，`206 audio/mpeg`，主机 `cdn2.indie.cn`。 |
| [djyde/mygo-lizhi](https://github.com/djyde/mygo-lizhi) | lizhi 1.1.0 | 搜索「天空」。《天空之城》拿到 mp3，`206`，主机 `testingcf.jsdelivr.net`。不用登录。 |
| [GYRYEZ/mygo-music-roamdial](https://github.com/GYRYEZ/mygo-music-roamdial) | roamdial 0.1.0 | 搜索「bbc」。*BBC UNHCR* 的直播流返回 `200 audio/mpeg`，主机 `stream.live.vc.bbcmedia.co.uk`。这是电台，不是曲库。 |

## 没有放进目录

| 仓库 | 原因 |
| --- | --- |
| [sogud/mygo-music-netease](https://github.com/sogud/mygo-music-netease) | 搜索「晴天」有 30 条。抽了前 6 条，播放要么是「无完整播放权限」，要么是网易云 `-460`（网络环境风险）。没有一条拿到音频。 |
| [Maker-World/mygo-music-migu](https://github.com/Maker-World/mygo-music-migu) | 搜索有结果。抽了 6 条，咪咕都返回版权地区限制（440001，「该内容暂无法在当前地区提供服务」）。没有音频。 |
| [specialhua/mygo-ximalaya](https://github.com/specialhua/mygo-ximalaya) | 能搜到节目《趣谈郭德纲》。打开单集后，播放接口返回「喜马拉雅接口暂不可用（927）」。没有音频。 |
| [shensl4499/mygo-music-xiaoyuzhou](https://github.com/shensl4499/mygo-music-xiaoyuzhou) | 搜索要求先连接账号。未登录的首页只有「连接账号」，没有可播单集。 |

哔哩哔哩那只虽然声明了 ffmpeg，标准音质并不依赖它，所以留在目录里，并在说明里写了限制。

## 这次没做的事

没有 iOS 模拟器，所以没有插件页和搜索结果的截图。不要把上面的 HTTP 状态看成手机上已经播出来了。真机还要再看插件页、钥匙串和 `AVPlayer` 是否接受这些地址。
