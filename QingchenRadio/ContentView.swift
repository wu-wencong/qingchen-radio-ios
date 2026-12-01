import SwiftUI
import MediaPlayer

struct ContentView: View {
    @EnvironmentObject var radio: RadioPlayer

    private var theme: Theme { Theme.forIndex(radio.index) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [theme.bg1, theme.bg2, Color.black]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                if geo.size.width > 720 && geo.size.width > geo.size.height {
                    iPadLayout(geo: geo)
                } else {
                    phoneLayout(geo: geo)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { radio.autoStart() }
    }

    // MARK: - iPhone 竖屏：单栏播放器

    private func phoneLayout(geo: GeometryProxy) -> some View {
        let side: CGFloat = 22
        let art = min(geo.size.width - side * 2, 330)
        return VStack(spacing: 0) {
            toolbar(pad: false)
            Spacer(minLength: 8)
            artworkView(size: art)
                .padding(.horizontal, side)
                .gesture(swipeGesture)
            pageDots
                .padding(.top, 18)
            Spacer(minLength: 8)
            metaView(alignCenter: true, pad: false)
                .padding(.horizontal, side)
            liveBar
                .padding(.horizontal, side)
                .padding(.top, 16)
            playerControls(pad: false)
                .padding(.top, 26)
            SystemVolumeView()
                .frame(height: 30)
                .padding(.horizontal, side + 6)
                .padding(.top, 24)
            bottomIcons
                .padding(.horizontal, side + 10)
                .padding(.top, 14)
                .padding(.bottom, max(10, geo.safeAreaInsets.bottom))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - iPad 横屏：左封面 右信息+台单+控制

    private func iPadLayout(geo: GeometryProxy) -> some View {
        let art = min(geo.size.height - 150, 430)
        return HStack(alignment: .center, spacing: 0) {
            VStack(spacing: 26) {
                artworkView(size: art)
                pageDots
            }
            .frame(width: geo.size.width * 0.44)
            .gesture(swipeGesture)

            VStack(alignment: .leading, spacing: 0) {
                toolbar(pad: true)
                metaView(alignCenter: false, pad: true)
                    .padding(.top, 34)
                liveBar
                    .frame(width: 300)
                    .padding(.top, 20)
                stationList
                    .padding(.top, 26)
                Spacer(minLength: 12)
                playerControls(pad: true)
                SystemVolumeView()
                    .frame(width: 300, height: 30)
                    .padding(.top, 22)
                bottomIcons
                    .frame(width: 300)
                    .padding(.top, 16)
                    .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(.trailing, 42)
            .padding(.leading, 12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - 顶部工具条

    private func toolbar(pad: Bool) -> some View {
        HStack {
            Image(systemName: "chevron.down")
                .font(.system(size: pad ? 17 : 15, weight: .semibold))
                .foregroundColor(.white.opacity(0.75))
                .frame(width: 34, height: 34)
            Spacer()
            Text("正在播放")
                .font(.system(size: pad ? 13 : 12, weight: .semibold))
                .foregroundColor(.white.opacity(0.72))
            Spacer()
            Image(systemName: "ellipsis")
                .font(.system(size: pad ? 18 : 16, weight: .bold))
                .foregroundColor(.white.opacity(0.75))
                .frame(width: 34, height: 34)
        }
        .padding(.top, 10)
        .padding(.horizontal, 8)
    }

    // MARK: - 大封面

    private func artworkView(size: CGFloat) -> some View {
        Image(radio.current.art)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.45), radius: 22, x: 0, y: 12)
            .animation(.easeInOut(duration: 0.25))
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 45)
            .onEnded { value in
                if value.translation.width < -50 {
                    radio.next()
                } else if value.translation.width > 50 {
                    radio.prev()
                }
            }
    }

    private var pageDots: some View {
        HStack(spacing: 7) {
            ForEach(0..<radio.stations.count, id: \.self) { i in
                Capsule()
                    .fill(i == radio.index ? theme.accent : Color.white.opacity(0.32))
                    .frame(width: i == radio.index ? 18 : 6, height: 6)
                    .animation(.easeInOut(duration: 0.2))
                    .onTapGesture { radio.tune(to: i) }
            }
        }
        .frame(height: 10)
    }

    // MARK: - 台名 / 副标题

    private func metaView(alignCenter: Bool, pad: Bool) -> some View {
        VStack(alignment: alignCenter ? .center : .leading, spacing: pad ? 8 : 6) {
            Text(radio.current.name)
                .font(.system(size: pad ? 32 : 25, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text("\(radio.current.subtitle) · \(radio.current.kbps) kbps")
                .font(.system(size: pad ? 17 : 14))
                .foregroundColor(.white.opacity(0.6))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .animation(.easeInOut(duration: 0.2))
    }

    // MARK: - 直播条

    private var liveBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 5) {
                Circle()
                    .fill(Color(red: 1, green: 0.23, blue: 0.23))
                    .frame(width: 6, height: 6)
                Text("LIVE")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(1)
                    .foregroundColor(.white)
            }
            LiveWave(color: theme.accent)
            Spacer(minLength: 4)
            Text(radio.isBuffering ? radio.statusText : "正在直播")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.55))
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .frame(height: 38)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.075))
        )
    }

    // MARK: - 播放器控制

    private func playerControls(pad: Bool) -> some View {
        HStack(alignment: .center, spacing: pad ? 34 : 26) {
            Button(action: {}) {
                Image(systemName: "shuffle")
                    .font(.system(size: pad ? 21 : 19))
                    .foregroundColor(.white.opacity(0.72))
                    .frame(width: 36, height: 44)
            }
            Button(action: { radio.prev() }) {
                Image(systemName: "backward.fill")
                    .font(.system(size: pad ? 28 : 25))
                    .foregroundColor(.white)
                    .frame(width: 48, height: 56)
            }
            Button(action: { radio.toggle() }) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: pad ? 74 : 66, height: pad ? 74 : 66)
                    if radio.isBuffering {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Color.black))
                    } else {
                        Image(systemName: radio.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: pad ? 27 : 24, weight: .bold))
                            .foregroundColor(.black)
                            .offset(x: radio.isPlaying ? 0 : 1)
                    }
                }
            }
            Button(action: { radio.next() }) {
                Image(systemName: "forward.fill")
                    .font(.system(size: pad ? 28 : 25))
                    .foregroundColor(.white)
                    .frame(width: 48, height: 56)
            }
            Button(action: {}) {
                Image(systemName: "repeat")
                    .font(.system(size: pad ? 21 : 19))
                    .foregroundColor(.white.opacity(0.72))
                    .frame(width: 36, height: 44)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - iPad 台单

    private var stationList: some View {
        VStack(spacing: 8) {
            ForEach(0..<radio.stations.count, id: \.self) { i in
                HStack(spacing: 12) {
                    Image(radio.stations[i].art)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 40, height: 40)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(radio.stations[i].name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text("\(radio.stations[i].subtitle) · \(radio.stations[i].kbps) kbps")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.55))
                            .lineLimit(1)
                    }
                    Spacer()
                    if i == radio.index {
                        LiveWave(color: theme.accent)
                            .frame(width: 26)
                    }
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(Color.white.opacity(i == radio.index ? 0.09 : 0.035))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .stroke(i == radio.index ? theme.accent.opacity(0.7) : Color.white.opacity(0.05),
                                lineWidth: i == radio.index ? 1.2 : 0.5)
                )
                .contentShape(Rectangle())
                .onTapGesture { radio.tune(to: i) }
            }
        }
        .frame(width: 340)
    }

    // MARK: - 底部功能

    private var bottomIcons: some View {
        HStack {
            AirPlayButton()
                .frame(width: 32, height: 28)
            Spacer()
            Image(systemName: "music.note.list")
                .font(.system(size: 18))
                .foregroundColor(.white.opacity(0.72))
                .frame(width: 32, height: 28)
            Spacer()
            Image(systemName: "waveform")
                .font(.system(size: 18))
                .foregroundColor(.white.opacity(0.72))
                .frame(width: 32, height: 28)
        }
    }
}

// MARK: - LIVE 动态波形

struct LiveWave: View {
    let color: Color
    @State private var on = false
    private let heights: [CGFloat] = [7, 14, 9, 16, 6, 12]

    var body: some View {
        HStack(alignment: .center, spacing: 2.5) {
            ForEach(0..<heights.count, id: \.self) { i in
                Capsule()
                    .fill(color)
                    .frame(width: 2.5, height: heights[i] * (on ? 1.0 : 0.45))
            }
        }
        .frame(height: 18)
        .onAppear {
            withAnimation(Animation.easeInOut(duration: 0.65).repeatForever(autoreverses: true)) {
                on = true
            }
        }
    }
}

// MARK: - 系统音量条（真音量，不是摆设）

struct SystemVolumeView: UIViewRepresentable {
    func makeUIView(context: Context) -> MPVolumeView {
        let v = MPVolumeView(frame: .zero)
        v.showsRouteButton = false
        v.tintColor = .white
        for sub in v.subviews {
            if let slider = sub as? UISlider {
                slider.minimumTrackTintColor = .white
                slider.maximumTrackTintColor = UIColor.white.withAlphaComponent(0.28)
                slider.thumbTintColor = .white
            }
        }
        return v
    }

    func updateUIView(_ uiView: MPVolumeView, context: Context) {}
}

// MARK: - AirPlay 入口

struct AirPlayButton: UIViewRepresentable {
    func makeUIView(context: Context) -> MPVolumeView {
        let v = MPVolumeView(frame: .zero)
        v.showsVolumeSlider = false
        v.showsRouteButton = true
        v.tintColor = .white
        return v
    }

    func updateUIView(_ uiView: MPVolumeView, context: Context) {}
}

// MARK: - 主题配色（随台标取色）

struct Theme {
    let bg1: Color
    let bg2: Color
    let accent: Color

    static func forIndex(_ i: Int) -> Theme {
        switch i {
        case 1:
            return Theme(bg1: Color(hex: 0x1B3B5C), bg2: Color(hex: 0x0A1622), accent: Color(hex: 0x5FB8E8))
        case 2:
            return Theme(bg1: Color(hex: 0x15304F), bg2: Color(hex: 0x08131F), accent: Color(hex: 0x4A9FE0))
        default:
            return Theme(bg1: Color(hex: 0x213D34), bg2: Color(hex: 0x0B1712), accent: Color(hex: 0xE8B84B))
        }
    }
}

// MARK: - 颜色

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
