import AppKit

private let idlePhrases = [
    "明天就去把公司炸掉吧！",
    "散了吧散了吧！",
    "想约小伙伴去摸鱼",
    "老板哪儿有我聪明呀！",
    "奥特曼也不想上班",
    "我要把便便扔到你头上！",
    "走，我们一起去毁灭地球！",
    "看我的！",
    "上班不摸鱼精神有问题",
    "我要发疯了，哇哈哈！",
    "总有一天把你们都吃掉！",
    "这就去把机密文件都删掉！",
    "抓个同事吃吃",
    "好的，收到，但不想干～",
    "我讨厌星期一、二、三、四、五！",
    "啦啦啦啦～",
    "交给我，就等着搞砸吧！",
    "今天摧毁哪里？",
    "今天就要梭哈A股！",
    "再看我就把你吃掉！",
    "我要把电脑砸掉！",
    "🎵～太阳当空照～我去炸公司～",
    "oi，今天就去绑架老板！",
    "oi，忙碌的一天又开始了，真讨厌……",
    "走，一起抢银行！",
    "今天不炸公司，炸证券交易所",
    "🎵～像一棵韭菜韭菜，随风飘摇～",
    "妈妈已经3分钟没揍我啦！",
    "奥特曼也抓不住我！",
    "你相信光吗？",
    "小猫咪的毛真干净，可以拿来擦屁股～",
    "好好读书，长大以后当韭菜！",
    "🎵～哈～几～米～",
    "🎵～啊～啊～五环你比四环多一环～",
    "小怪兽打奥特曼～",
    "看我把公司干倒闭！",
    "开会不如去烤肉🍖",
    "嗝儿——"
]

private let walkingPhrases = [
    "我要去哪里？我也不知道！", "散了吧散了吧！", "出去溜达一下！", "让一让，让一让！"
]

private let actionPhrases: [String: [String]] = [
    "waving": ["嗨！看见我了吗？", "本怪兽闪亮登场！"],
    "jumping": ["小怪兽起飞！", "看我的！", "哈哈哈成功！"],
    "failed": ["这一定不是我的错！", "系统针对我！", "我裂开了……"],
    "waiting": ["所以……还要等多久？", "你是不是忘记我了？"],
    "working": ["老板又来了……", "上班不摸鱼精神有问题", "好的，收到，但不想干～"],
    "review": ["让我看看谁又搞砸了。", "嗯……问题很大！"]
]

private let clickPhrases = ["干嘛？", "再戳我就把你吃掉！", "不要一直戳我！"]

private let introductionPhrases = [
    "我是塔一宿，怪兽小学四年学生",
    "我讨厌做作业！",
    "怎么才能不做作业呢？",
    "把学校炸掉不就好了？！"
]

private func intervalFromEnvironment(_ name: String, fallback: TimeInterval) -> TimeInterval {
    guard let raw = ProcessInfo.processInfo.environment[name], let value = TimeInterval(raw), value > 0 else {
        return fallback
    }
    return value
}

final class CenteredTextFieldCell: NSTextFieldCell {
    override func drawingRect(forBounds rect: NSRect) -> NSRect {
        var result = super.drawingRect(forBounds: rect)
        let textHeight = cellSize(forBounds: rect).height
        result.origin.y += max(0, (rect.height - textHeight) / 2)
        result.size.height = min(textHeight, rect.height)
        return result
    }
}

final class ComicBubbleView: NSView {
    let label = NSTextField(labelWithString: "")

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.shadowColor = NSColor.black.cgColor
        layer?.shadowOpacity = 0.2
        layer?.shadowRadius = 9
        layer?.shadowOffset = CGSize(width: 0, height: -3)

        label.cell = CenteredTextFieldCell(textCell: "")
        label.alignment = .center
        label.maximumNumberOfLines = 2
        label.lineBreakMode = .byWordWrapping
        label.font = .systemFont(ofSize: 15, weight: .bold)
        label.textColor = .black
        label.backgroundColor = .clear
        label.isBezeled = false
        label.drawsBackground = false
        addSubview(label)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layout() {
        super.layout()
        label.frame = NSRect(x: 18, y: 18, width: bounds.width - 36, height: bounds.height - 28)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let body = NSRect(x: 1.5, y: 17.5, width: bounds.width - 3, height: bounds.height - 19)
        let path = NSBezierPath(roundedRect: body, xRadius: 18, yRadius: 18)
        path.move(to: NSPoint(x: bounds.width * 0.68, y: 18))
        path.line(to: NSPoint(x: bounds.width * 0.73, y: 2))
        path.line(to: NSPoint(x: bounds.width * 0.79, y: 18))
        path.close()
        NSColor.white.setFill()
        path.fill()
        NSColor.black.withAlphaComponent(0.72).setStroke()
        path.lineWidth = 2
        path.stroke()
    }
}

final class PetView: NSView {
    private let bubble = ComicBubbleView()
    private let imageView = NSImageView()
    private var frames: [NSImage] = []
    private var idleFrames: [NSImage] = []
    private var rightFrames: [NSImage] = []
    private var leftFrames: [NSImage] = []
    private var backFrames: [NSImage] = []
    private var frontWalkFrames: [NSImage] = []
    private var actionFrames: [String: [NSImage]] = [:]
    private var frameIndex = 0
    private var animationTimer: Timer?
    private var isWalking = false
    private var dragStartOnScreen: NSPoint?
    private var windowStartOrigin: NSPoint?
    private var didDrag = false
    var onSpeakNow: (() -> Void)?
    var onTogglePause: (() -> Void)?
    var onWalkNow: (() -> Void)?
    var onActionNow: (() -> Void)?
    var onPetClick: (() -> Void)?
    var onInteraction: (() -> Void)?
    var onIntroduce: (() -> Void)?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor

        bubble.isHidden = true
        addSubview(bubble)

        imageView.imageScaling = .scaleProportionallyUpOrDown
        imageView.animates = false
        addSubview(imageView)

        loadFrames()
        startAnimation()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func hitTest(_ point: NSPoint) -> NSView? {
        isOpaquePetPixel(at: point) ? self : nil
    }

    private func isOpaquePetPixel(at point: NSPoint) -> Bool {
        guard imageView.frame.contains(point),
              let image = imageView.image,
              let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil),
              let data = cgImage.dataProvider?.data,
              let bytes = CFDataGetBytePtr(data) else { return false }

        let imageSize = NSSize(width: cgImage.width, height: cgImage.height)
        let scale = min(imageView.bounds.width / imageSize.width,
                        imageView.bounds.height / imageSize.height)
        let renderedSize = NSSize(width: imageSize.width * scale, height: imageSize.height * scale)
        let renderedOrigin = NSPoint(
            x: imageView.frame.minX + (imageView.bounds.width - renderedSize.width) / 2,
            y: imageView.frame.minY + (imageView.bounds.height - renderedSize.height) / 2
        )
        let renderedRect = NSRect(origin: renderedOrigin, size: renderedSize)
        guard renderedRect.contains(point) else { return false }

        let normalizedX = (point.x - renderedRect.minX) / renderedRect.width
        let normalizedY = (point.y - renderedRect.minY) / renderedRect.height
        let pixelX = min(cgImage.width - 1, max(0, Int(normalizedX * CGFloat(cgImage.width))))
        let pixelY = min(cgImage.height - 1, max(0, cgImage.height - 1 - Int(normalizedY * CGFloat(cgImage.height))))
        let alphaInfo = cgImage.alphaInfo
        guard alphaInfo != .none, alphaInfo != .noneSkipFirst, alphaInfo != .noneSkipLast else { return true }
        let offset = pixelY * cgImage.bytesPerRow + pixelX * cgImage.bitsPerPixel / 8
        let alphaOffset: Int
        switch alphaInfo {
        case .first, .premultipliedFirst: alphaOffset = 0
        default: alphaOffset = max(0, cgImage.bitsPerPixel / 8 - 1)
        }
        return bytes[offset + alphaOffset] >= 28
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func layout() {
        super.layout()
        bubble.frame = NSRect(x: 12, y: 197, width: bounds.width - 24, height: 82)
        imageView.frame = NSRect(x: 112, y: 8, width: 196, height: 208)
    }

    private func loadFrames() {
        guard let resources = Bundle.main.resourceURL else { return }
        idleFrames = (0..<6).compactMap { index in
            NSImage(contentsOf: resources.appendingPathComponent("idle-\(index).png"))
        }
        rightFrames = (0..<8).compactMap { index in
            NSImage(contentsOf: resources.appendingPathComponent("right-\(index).png"))
        }
        leftFrames = (0..<8).compactMap { index in
            NSImage(contentsOf: resources.appendingPathComponent("left-\(index).png"))
        }
        backFrames = (0..<4).compactMap { index in
            NSImage(contentsOf: resources.appendingPathComponent("back-\(index).png"))
        }
        frontWalkFrames = (0..<4).compactMap { index in
            NSImage(contentsOf: resources.appendingPathComponent("front-walk-\(index).png"))
        }
        let actionSpecs = [
            ("waving", 4), ("jumping", 5), ("failed", 8),
            ("waiting", 6), ("working", 6), ("review", 6)
        ]
        actionFrames = Dictionary(uniqueKeysWithValues: actionSpecs.compactMap { name, count in
            let loaded = (0..<count).compactMap { index in
                NSImage(contentsOf: resources.appendingPathComponent("\(name)-\(index).png"))
            }
            return loaded.isEmpty ? nil : (name, loaded)
        })
        frames = idleFrames
        imageView.image = frames.first
    }

    private func startAnimation() {
        animationTimer?.invalidate()
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.24, repeats: true) { [weak self] _ in
            guard let self, !self.frames.isEmpty else { return }
            self.frameIndex = (self.frameIndex + 1) % self.frames.count
            self.imageView.image = self.frames[self.frameIndex]
            self.imageView.frame.origin.y = 8 + (self.isWalking && self.frameIndex % 2 == 0 ? 3 : 0)
        }
    }

    func beginWalking(deltaX: CGFloat, deltaY: CGFloat) {
        isWalking = true
        frameIndex = 0
        if abs(deltaY) > abs(deltaX) * 1.8 {
            if deltaY > 0 {
                frames = backFrames.isEmpty ? idleFrames : backFrames
            } else {
                frames = frontWalkFrames.isEmpty ? idleFrames : frontWalkFrames
            }
        } else if deltaX < 0 {
            frames = leftFrames.isEmpty ? idleFrames : leftFrames
        } else {
            frames = rightFrames.isEmpty ? idleFrames : rightFrames
        }
    }

    func endWalking() {
        isWalking = false
        frameIndex = 0
        frames = idleFrames
        imageView.image = frames.first
        imageView.frame.origin.y = 8
    }

    func beginRandomAction() -> String? {
        guard let selected = actionFrames.randomElement(), beginAction(named: selected.key) else { return nil }
        return selected.key
    }

    @discardableResult
    func beginAction(named name: String) -> Bool {
        guard !isWalking, let selected = actionFrames[name], !selected.isEmpty else { return false }
        frameIndex = 0
        frames = selected
        imageView.image = frames.first
        return true
    }

    func endAction() {
        guard !isWalking else { return }
        frameIndex = 0
        frames = idleFrames
        imageView.image = frames.first
    }

    func showBubble(_ text: String) {
        bubble.label.stringValue = text
        bubble.layer?.removeAllAnimations()
        bubble.alphaValue = 0
        bubble.isHidden = false
        bubble.frame.origin.y = 189
        let pop = CAKeyframeAnimation(keyPath: "transform.scale")
        pop.values = [0.76, 1.08, 0.98, 1.0]
        pop.keyTimes = [0, 0.55, 0.82, 1]
        pop.duration = 0.34
        pop.timingFunction = CAMediaTimingFunction(name: .easeOut)
        bubble.layer?.add(pop, forKey: "comic-pop")
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.3
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            bubble.animator().alphaValue = 1
            bubble.animator().setFrameOrigin(NSPoint(x: 12, y: 197))
        }
    }

    func hideBubble() {
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.22
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            bubble.animator().alphaValue = 0
            bubble.animator().setFrameOrigin(NSPoint(x: 12, y: 191))
        }, completionHandler: { [weak self] in self?.bubble.isHidden = true })
    }

    override func rightMouseDown(with event: NSEvent) {
        onInteraction?()
        let menu = NSMenu()
        let introduce = NSMenuItem(title: "介绍自己", action: #selector(introduce), keyEquivalent: "")
        introduce.target = self
        menu.addItem(introduce)
        let speak = NSMenuItem(title: "现在说一句", action: #selector(speakNow), keyEquivalent: "")
        speak.target = self
        menu.addItem(speak)
        let pause = NSMenuItem(title: "暂停 / 继续随机台词", action: #selector(togglePause), keyEquivalent: "")
        pause.target = self
        menu.addItem(pause)
        let walk = NSMenuItem(title: "现在随机走动一次", action: #selector(walkNow), keyEquivalent: "")
        walk.target = self
        menu.addItem(walk)
        let action = NSMenuItem(title: "现在随机换一个动作", action: #selector(actionNow), keyEquivalent: "")
        action.target = self
        menu.addItem(action)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "退出小怪兽", action: #selector(quitApp), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        NSMenu.popUpContextMenu(menu, with: event, for: self)
    }

    @objc private func speakNow() { onSpeakNow?() }
    @objc private func introduce() { onIntroduce?() }
    @objc private func togglePause() { onTogglePause?() }
    @objc private func walkNow() { onWalkNow?() }
    @objc private func actionNow() { onActionNow?() }
    @objc private func quitApp() { NSApp.terminate(nil) }

    override func mouseDown(with event: NSEvent) {
        onInteraction?()
        dragStartOnScreen = NSEvent.mouseLocation
        windowStartOrigin = window?.frame.origin
        didDrag = false
    }

    override func mouseDragged(with event: NSEvent) {
        guard let start = dragStartOnScreen, let origin = windowStartOrigin else { return }
        let current = NSEvent.mouseLocation
        if hypot(current.x - start.x, current.y - start.y) > 4 { didDrag = true }
        window?.setFrameOrigin(NSPoint(x: origin.x + current.x - start.x,
                                       y: origin.y + current.y - start.y))
    }

    override func mouseUp(with event: NSEvent) {
        if !didDrag { onPetClick?() }
        dragStartOnScreen = nil
        windowStartOrigin = nil
    }
}

final class PetPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: PetPanel!
    private var petView: PetView!
    private var speechTimer: Timer?
    private var hideTimer: Timer?
    private var walkTimer: Timer?
    private var movementTimer: Timer?
    private var actionTimer: Timer?
    private var actionEndTimer: Timer?
    private var inactivityTimer: Timer?
    private var introductionTimer: Timer?
    private var paused = false
    private var recentClickCount = 0
    private var lastClickAt = Date.distantPast

    func applicationDidFinishLaunching(_ notification: Notification) {
        let size = NSSize(width: 420, height: 285)
        let visible = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1200, height: 800)
        let testStartsAtTop = ProcessInfo.processInfo.environment["PET_TEST_START_TOP"] == "1"
        let origin = NSPoint(x: visible.maxX - size.width - 24,
                             y: testStartsAtTop ? visible.maxY - size.height - 24 : visible.minY + 24)
        panel = PetPanel(contentRect: NSRect(origin: origin, size: size),
                         styleMask: [.borderless, .nonactivatingPanel],
                         backing: .buffered,
                         defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.isMovableByWindowBackground = true
        panel.ignoresMouseEvents = false

        petView = PetView(frame: NSRect(origin: .zero, size: size))
        petView.onSpeakNow = { [weak self] in self?.speak() }
        petView.onTogglePause = { [weak self] in self?.togglePause() }
        petView.onWalkNow = { [weak self] in self?.walkRandomly() }
        petView.onActionNow = { [weak self] in self?.performRandomAction() }
        petView.onPetClick = { [weak self] in self?.respondToClick() }
        petView.onInteraction = { [weak self] in self?.scheduleInactivityReminder() }
        petView.onIntroduce = { [weak self] in self?.introducePet() }
        panel.contentView = petView
        panel.orderFrontRegardless()

        scheduleNextSpeech()
        scheduleNextWalk()
        scheduleNextAction()
        scheduleInactivityReminder()
        Timer.scheduledTimer(withTimeInterval: 0.8, repeats: false) { [weak self] _ in
            self?.showBubble("oi，我来上班了！", duration: 3.8)
        }
    }

    private func scheduleNextSpeech() {
        speechTimer?.invalidate()
        guard !paused else { return }
        let interval = intervalFromEnvironment("PET_SPEECH_INTERVAL_SECONDS", fallback: 15 * 60)
        speechTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            self?.speak()
            self?.scheduleNextSpeech()
        }
    }

    private func scheduleNextWalk() {
        walkTimer?.invalidate()
        let interval = intervalFromEnvironment("PET_WALK_INTERVAL_SECONDS", fallback: 45 * 60)
        walkTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            self?.walkRandomly()
            self?.scheduleNextWalk()
        }
    }

    private func scheduleNextAction() {
        actionTimer?.invalidate()
        let interval = intervalFromEnvironment("PET_ACTION_INTERVAL_SECONDS", fallback: 30 * 60)
        actionTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            self?.performRandomAction()
            self?.scheduleNextAction()
        }
    }

    private func scheduleInactivityReminder() {
        inactivityTimer?.invalidate()
        let interval = intervalFromEnvironment("PET_INACTIVITY_INTERVAL_SECONDS", fallback: 30 * 60)
        inactivityTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            self?.showBubble("你是不是忘记我了？", duration: 5.2)
            self?.scheduleInactivityReminder()
        }
    }

    private func performRandomAction() {
        guard movementTimer == nil, let action = petView.beginRandomAction() else { return }
        showContextPhrase(actionPhrases[action] ?? idlePhrases)
        actionEndTimer?.invalidate()
        let duration = intervalFromEnvironment("PET_ACTION_DURATION_SECONDS", fallback: 4.2)
        actionEndTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            self?.petView.endAction()
        }
    }

    private func speak() {
        guard let phrase = idlePhrases.randomElement() else { return }
        showBubble(phrase, duration: 5.2)
    }

    private func showContextPhrase(_ pool: [String]) {
        guard let phrase = pool.randomElement() else { return }
        showBubble(phrase, duration: 4.4)
    }

    private func showBubble(_ phrase: String, duration: TimeInterval) {
        petView.showBubble(phrase)
        hideTimer?.invalidate()
        hideTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            self?.petView.hideBubble()
        }
    }

    private func introducePet() {
        introductionTimer?.invalidate()
        hideTimer?.invalidate()
        actionEndTimer?.invalidate()
        movementTimer?.invalidate()
        movementTimer = nil
        petView.endWalking()
        let actions = ["waving", "failed", "waiting", "jumping"]
        var index = 0
        petView.beginAction(named: actions[index])
        petView.showBubble(introductionPhrases[index])
        introductionTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            index += 1
            if index < introductionPhrases.count {
                self.petView.beginAction(named: actions[index])
                self.petView.showBubble(introductionPhrases[index])
            } else {
                timer.invalidate()
                self.introductionTimer = nil
                self.petView.hideBubble()
                self.petView.endAction()
            }
        }
    }

    private func respondToClick() {
        let now = Date()
        recentClickCount = now.timeIntervalSince(lastClickAt) < 1.4 ? recentClickCount + 1 : 1
        lastClickAt = now
        let index = min(recentClickCount - 1, clickPhrases.count - 1)
        showBubble(clickPhrases[index], duration: 3.4)
    }

    private func walkRandomly() {
        guard movementTimer == nil, let screen = panel.screen ?? NSScreen.main else { return }
        actionEndTimer?.invalidate()
        petView.endAction()
        let visible = screen.visibleFrame
        let start = panel.frame.origin
        let directions: [(CGFloat, CGFloat)] = [
            (-1, 0), (1, 0), (0, -1), (0, 1),
            (-0.707, -0.707), (-0.707, 0.707), (0.707, -0.707), (0.707, 0.707)
        ]
        let forcedDirection: (CGFloat, CGFloat)?
        switch ProcessInfo.processInfo.environment["PET_WALK_DIRECTION"]?.lowercased() {
        case "down": forcedDirection = (0, -1)
        case "up": forcedDirection = (0, 1)
        case "left": forcedDirection = (-1, 0)
        case "right": forcedDirection = (1, 0)
        default: forcedDirection = nil
        }
        guard let direction = forcedDirection ?? directions.randomElement() else { return }
        let distance = CGFloat.random(in: 180...520)
        var target = NSPoint(x: start.x + direction.0 * distance,
                             y: start.y + direction.1 * distance)
        target.x = min(max(target.x, visible.minX), visible.maxX - panel.frame.width)
        target.y = min(max(target.y, visible.minY), visible.maxY - panel.frame.height)
        let dx = target.x - start.x
        let dy = target.y - start.y
        guard hypot(dx, dy) > 30 else { return }

        petView.beginWalking(deltaX: dx, deltaY: dy)
        showContextPhrase(walkingPhrases)
        let duration = intervalFromEnvironment("PET_WALK_DURATION_SECONDS", fallback: Double.random(in: 7...13))
        let began = Date()
        movementTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            let progress = min(1, Date().timeIntervalSince(began) / duration)
            let eased = progress * progress * (3 - 2 * progress)
            self.panel.setFrameOrigin(NSPoint(x: start.x + dx * eased, y: start.y + dy * eased))
            if progress >= 1 {
                timer.invalidate()
                self.movementTimer = nil
                self.petView.endWalking()
            }
        }
    }

    private func togglePause() {
        paused.toggle()
        if paused {
            speechTimer?.invalidate()
            petView.showBubble("先安静一会儿……")
            hideTimer?.invalidate()
            hideTimer = Timer.scheduledTimer(withTimeInterval: 2.2, repeats: false) { [weak self] _ in
                self?.petView.hideBubble()
            }
        } else {
            petView.showBubble("我又回来啦！")
            scheduleNextSpeech()
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
