import Foundation

/// 一路音源。每台只保留一路最好的源，不再自动换源。
struct Source {
    let name: String
    let urlString: String
    let kbps: Int

    var url: URL { URL(string: urlString)! }
}

struct Station: Identifiable {
    let id: Int
    let name: String
    let subtitle: String
    let art: String
    let sources: [Source]

    /// 主源码率，界面上显示用
    var kbps: Int { sources.first?.kbps ?? 0 }

    var url: URL { sources[0].url }

    // 3 台，每台单源。顺序与安卓车机版 / 手机版一致。
    // 清晨：蜻蜓 HLS 4915（11-13 用户拍板要的那路，裸 MP3 发闷已淘汰）
    // 891：192k.aac（唯一源）
    // 犀牛：喜马拉雅 2572（蜻蜓 20211668 是 TS 封装，车机无声）
    static let all: [Station] = [
        Station(id: 0,
                name: "清晨音乐台",
                subtitle: "晨间轻音乐",
                art: "st_01",
                sources: [
                    Source(name: "主线路", urlString: "https://ls.qingting.fm/live/4915.m3u8", kbps: 65)
                ]),

        Station(id: 1,
                name: "891 线上音乐台",
                subtitle: "华语流行",
                art: "st_02",
                sources: [
                    Source(name: "fm891", urlString: "https://live.fm891.net/192k.aac", kbps: 269)
                ]),

        Station(id: 2,
                name: "FM99.9 犀牛音乐",
                subtitle: "石家庄鹿泉",
                art: "st_12",
                sources: [
                    Source(name: "喜马拉雅", urlString: "https://live.xmcdn.com/live/2572/64.m3u8", kbps: 64)
                ])
    ]
}
