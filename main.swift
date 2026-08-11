import AppKit
import ApplicationServices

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
    "嗝儿——",
    "上班可以，工作不行！",
    "让我看看今天该摸哪条鱼～",
    "好的，收到，稍后遗忘。",
    "开会十分钟，灵魂出走两小时。",
    "这不是工位，这是爸爸关我禁闭的瓶子！",
    "梦想还是要有的，比如明天不用上班。",
    "认真工作一分钟，奖励自己摸鱼半小时。",
    "这个项目很有前途，建议交给有前途的人。",
    "工位坐得住，灵魂留不住！",
    "塔一宿宣布：今天的工作全部留给明天！",
    "老板才是怪兽吧！快去呼叫奥特曼！",
    "🎵～炸完这栋，炸那栋～",
    "我是外星人，外星人只需要捣蛋，不需要上班！",
    "我可是唯一一只骑着奥特曼飞往太空的怪兽！",
    "我不喜欢这里！都是班味儿！",
    "你就是传说中的牛马吗？",
    "为什么有的牛马在草原，有的在工位？",
    "我讨厌学数学！",
    "搞不定的就通通炸掉！"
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

private struct DesktopDestroyTarget {
    let url: URL
    let frame: NSRect?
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

final class ConfirmationButton: NSButton {
    var onClick: (() -> Void)?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        guard isEnabled else { return }
        onClick?()
    }
}

final class PetView: NSView {
    private let bubble = ComicBubbleView()
    private let imageView = NSImageView()
    private let confirmButton = ConfirmationButton(title: "没错", target: nil, action: nil)
    private let rejectButton = ConfirmationButton(title: "不对", target: nil, action: nil)
    private var frames: [NSImage] = []
    private var idleFrames: [NSImage] = []
    private var rightFrames: [NSImage] = []
    private var leftFrames: [NSImage] = []
    private var backFrames: [NSImage] = []
    private var frontWalkFrames: [NSImage] = []
    private var actionFrames: [String: [NSImage]] = [:]
    private var frameIndex = 0
    private var animationTimer: Timer?
    private var repeatsCurrentAnimation = true
    private var animationReachedEnd: (() -> Void)?
    private var isWalking = false
    private var dragStartOnScreen: NSPoint?
    private var windowStartOrigin: NSPoint?
    private var didDrag = false
    private var handledConfirmationClick = false
    var onSpeakNow: (() -> Void)?
    var onTogglePause: (() -> Void)?
    var onWalkNow: (() -> Void)?
    var onActionNow: (() -> Void)?
    var onPetClick: (() -> Void)?
    var onInteraction: (() -> Void)?
    var onIntroduce: (() -> Void)?
    var onDestroyFile: (() -> Void)?
    var onConfirmDestroy: (() -> Void)?
    var onRejectDestroy: (() -> Void)?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor

        bubble.isHidden = true
        addSubview(bubble)

        imageView.imageScaling = .scaleProportionallyUpOrDown
        imageView.animates = false
        addSubview(imageView)

        configureConfirmationButton(confirmButton)
        configureConfirmationButton(rejectButton)
        confirmButton.onClick = { [weak self] in self?.confirmDestroySelection() }
        rejectButton.onClick = { [weak self] in self?.rejectDestroySelection() }

        loadFrames()
        startAnimation()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func hitTest(_ point: NSPoint) -> NSView? {
        for button in [confirmButton, rejectButton] where !button.isHidden && button.frame.contains(point) {
            // Keep confirmation clicks in PetView. Borderless non-activating panels
            // can otherwise consume an NSButton's first click before its action fires.
            return self
        }
        return isOpaquePetPixel(at: point) ? self : nil
    }

    override var mouseDownCanMoveWindow: Bool { false }

    private func configureConfirmationButton(_ button: ConfirmationButton) {
        button.isBordered = false
        button.font = .systemFont(ofSize: 13, weight: .semibold)
        button.contentTintColor = .black
        button.wantsLayer = true
        button.layer?.backgroundColor = NSColor.white.cgColor
        button.layer?.cornerRadius = 14
        button.layer?.borderWidth = 1.5
        button.layer?.borderColor = NSColor.black.withAlphaComponent(0.72).cgColor
        button.layer?.shadowColor = NSColor.black.cgColor
        button.layer?.shadowOpacity = 0.18
        button.layer?.shadowRadius = 4
        button.layer?.shadowOffset = CGSize(width: 0, height: -2)
        button.isHidden = true
        addSubview(button)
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
        confirmButton.frame = NSRect(x: bounds.midX - 70, y: 2, width: 62, height: 28)
        rejectButton.frame = NSRect(x: bounds.midX + 8, y: 2, width: 62, height: 28)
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
            ("waiting", 6), ("working", 6), ("review", 6),
            ("point", 6), ("kick", 8)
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
            if self.repeatsCurrentAnimation {
                self.frameIndex = (self.frameIndex + 1) % self.frames.count
            } else if self.frameIndex < self.frames.count - 1 {
                self.frameIndex += 1
            } else {
                return
            }
            self.imageView.image = self.frames[self.frameIndex]
            self.imageView.frame.origin.y = 8 + (self.isWalking && self.frameIndex % 2 == 0 ? 3 : 0)
            if !self.repeatsCurrentAnimation, self.frameIndex == self.frames.count - 1 {
                let completion = self.animationReachedEnd
                self.animationReachedEnd = nil
                completion?()
            }
        }
    }

    func beginWalking(deltaX: CGFloat, deltaY: CGFloat) {
        repeatsCurrentAnimation = true
        animationReachedEnd = nil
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
        repeatsCurrentAnimation = true
        animationReachedEnd = nil
        isWalking = false
        frameIndex = 0
        frames = idleFrames
        imageView.image = frames.first
        imageView.frame.origin.y = 8
    }

    func beginRandomAction() -> String? {
        let automaticNames = ["waving", "jumping", "failed", "waiting", "working", "review"]
        guard let name = automaticNames.randomElement(), beginAction(named: name) else { return nil }
        return name
    }

    @discardableResult
    func beginAction(named name: String) -> Bool {
        guard !isWalking, let selected = actionFrames[name], !selected.isEmpty else { return false }
        repeatsCurrentAnimation = true
        animationReachedEnd = nil
        frameIndex = 0
        frames = selected
        imageView.image = frames.first
        return true
    }

    @discardableResult
    func beginDestroyAction(named name: String, facingLeft: Bool) -> Bool {
        guard beginAction(named: name) else { return false }
        // Mirror the bitmap itself. Applying a negative layer transform to an
        // NSImageView in a borderless panel shifts its visual bounds and clips
        // the extended pointing arm outside the pet window.
        if facingLeft {
            frames = frames.map(horizontalMirror)
            imageView.image = frames.first
        }
        imageView.layer?.transform = CATransform3DIdentity
        return true
    }

    private func horizontalMirror(_ image: NSImage) -> NSImage {
        let mirrored = NSImage(size: image.size)
        mirrored.lockFocus()
        NSGraphicsContext.current?.imageInterpolation = .high
        let transform = NSAffineTransform()
        transform.translateX(by: image.size.width, yBy: 0)
        transform.scaleX(by: -1, yBy: 1)
        transform.concat()
        image.draw(in: NSRect(origin: .zero, size: image.size),
                   from: .zero,
                   operation: .copy,
                   fraction: 1)
        mirrored.unlockFocus()
        return mirrored
    }

    @discardableResult
    func beginDestroyPointing(facingLeft: Bool, completion: @escaping () -> Void) -> Bool {
        guard beginDestroyAction(named: "point", facingLeft: facingLeft) else { return false }
        repeatsCurrentAnimation = false
        animationReachedEnd = completion
        if frames.count == 1 {
            animationReachedEnd = nil
            DispatchQueue.main.async(execute: completion)
        }
        return true
    }

    func endAction() {
        guard !isWalking else { return }
        repeatsCurrentAnimation = true
        animationReachedEnd = nil
        frameIndex = 0
        frames = idleFrames
        imageView.image = frames.first
        imageView.layer?.transform = CATransform3DIdentity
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

    func showDestroyConfirmation() {
        confirmButton.alphaValue = 0
        rejectButton.alphaValue = 0
        confirmButton.isHidden = false
        rejectButton.isHidden = false
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.2
            confirmButton.animator().alphaValue = 1
            rejectButton.animator().alphaValue = 1
        }
    }

    func hideDestroyConfirmation() {
        confirmButton.isHidden = true
        rejectButton.isHidden = true
        onConfirmDestroy = nil
        onRejectDestroy = nil
    }

    @objc private func confirmDestroySelection() { onConfirmDestroy?() }
    @objc private func rejectDestroySelection() { onRejectDestroy?() }

    override func rightMouseDown(with event: NSEvent) {
        onInteraction?()
        let menu = NSMenu()
        let introduce = NSMenuItem(title: "介绍自己", action: #selector(introduce), keyEquivalent: "")
        introduce.target = self
        menu.addItem(introduce)
        let destroy = NSMenuItem(title: "摧毁文件", action: #selector(destroyFile), keyEquivalent: "")
        destroy.target = self
        menu.addItem(destroy)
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
    @objc private func destroyFile() { onDestroyFile?() }
    @objc private func togglePause() { onTogglePause?() }
    @objc private func walkNow() { onWalkNow?() }
    @objc private func actionNow() { onActionNow?() }
    @objc private func quitApp() { NSApp.terminate(nil) }

    override func mouseDown(with event: NSEvent) {
        onInteraction?()
        let point = convert(event.locationInWindow, from: nil)
        if !confirmButton.isHidden && confirmButton.frame.contains(point) {
            handledConfirmationClick = true
            confirmDestroySelection()
            return
        }
        if !rejectButton.isHidden && rejectButton.frame.contains(point) {
            handledConfirmationClick = true
            rejectDestroySelection()
            return
        }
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
        if handledConfirmationClick {
            handledConfirmationClick = false
            dragStartOnScreen = nil
            windowStartOrigin = nil
            return
        }
        if !didDrag { onPetClick?() }
        dragStartOnScreen = nil
        windowStartOrigin = nil
    }
}

final class PetPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class TargetingOverlayView: NSView {
    var onSelect: ((CGPoint) -> Void)?
    var onCancel: (() -> Void)?

    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .crosshair)
    }

    override func mouseMoved(with event: NSEvent) {
        NSCursor.crosshair.set()
    }

    override func mouseDown(with event: NSEvent) {
        let quartzPoint = event.cgEvent?.location ?? CGEvent(source: nil)?.location ?? .zero
        onSelect?(quartzPoint)
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { onCancel?() } else { super.keyDown(with: event) }
    }
}

final class TargetingPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

final class ExplosionView: NSView {
    private let imageView = NSImageView()
    private var frames: [NSImage] = []
    private var index = 0
    private var timer: Timer?
    var onFinished: (() -> Void)?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        imageView.imageScaling = .scaleProportionallyUpOrDown
        addSubview(imageView)
        if let resources = Bundle.main.resourceURL {
            frames = (0..<8).compactMap { index in
                NSImage(contentsOf: resources.appendingPathComponent("cloud-\(index).png"))
            }
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layout() {
        super.layout()
        imageView.frame = bounds
    }

    func play() {
        guard !frames.isEmpty else { onFinished?(); return }
        index = 0
        imageView.image = frames[0]
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.18, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            self.index += 1
            if self.index >= self.frames.count {
                timer.invalidate()
                self.timer = nil
                self.onFinished?()
            } else {
                self.imageView.image = self.frames[self.index]
            }
        }
    }
}

final class ExplosionPanel: NSPanel {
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
    private var destroySequenceTimer: Timer?
    private var targetingPanels: [TargetingPanel] = []
    private var explosionPanel: ExplosionPanel?
    private var destroySequenceActive = false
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
        petView.onDestroyFile = { [weak self] in self?.beginDestroyFileSelection() }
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
        let interval = intervalFromEnvironment("PET_SPEECH_INTERVAL_SECONDS", fallback: 10 * 60)
        speechTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            self?.speak()
            self?.scheduleNextSpeech()
        }
    }

    private func scheduleNextWalk() {
        walkTimer?.invalidate()
        let interval = intervalFromEnvironment("PET_WALK_INTERVAL_SECONDS", fallback: 30 * 60)
        walkTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            self?.walkRandomly()
            self?.scheduleNextWalk()
        }
    }

    private func scheduleNextAction() {
        actionTimer?.invalidate()
        let interval = intervalFromEnvironment("PET_ACTION_INTERVAL_SECONDS", fallback: 20 * 60)
        actionTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            self?.performRandomAction()
            self?.scheduleNextAction()
        }
    }

    private func scheduleInactivityReminder() {
        inactivityTimer?.invalidate()
        let interval = intervalFromEnvironment("PET_INACTIVITY_INTERVAL_SECONDS", fallback: 30 * 60)
        inactivityTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            guard let self else { return }
            if !self.destroySequenceActive {
                self.showBubble("你是不是忘记我了？", duration: 5.2)
            }
            self.scheduleInactivityReminder()
        }
    }

    private func performRandomAction() {
        guard !destroySequenceActive else { return }
        guard movementTimer == nil, let action = petView.beginRandomAction() else { return }
        showContextPhrase(actionPhrases[action] ?? idlePhrases)
        actionEndTimer?.invalidate()
        let duration = intervalFromEnvironment("PET_ACTION_DURATION_SECONDS", fallback: 4.2)
        actionEndTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            self?.petView.endAction()
        }
    }

    private func speak() {
        guard !destroySequenceActive else { return }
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
        guard !destroySequenceActive else { return }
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
        guard !destroySequenceActive else { return }
        let now = Date()
        recentClickCount = now.timeIntervalSince(lastClickAt) < 1.4 ? recentClickCount + 1 : 1
        lastClickAt = now
        let index = min(recentClickCount - 1, clickPhrases.count - 1)
        showBubble(clickPhrases[index], duration: 3.4)
    }

    private func beginDestroyFileSelection() {
        guard !destroySequenceActive else { return }
        destroySequenceActive = true
        actionEndTimer?.invalidate()
        introductionTimer?.invalidate()
        hideTimer?.invalidate()
        movementTimer?.invalidate()
        movementTimer = nil
        petView.endWalking()
        petView.endAction()
        petView.showBubble("瞄准一个桌面文件，按 Esc 取消")
        showTargetingOverlays()
    }

    private func showTargetingOverlays() {
        closeTargetingOverlays()
        NSApp.activate(ignoringOtherApps: true)
        for screen in NSScreen.screens {
            let overlay = TargetingPanel(contentRect: screen.frame,
                                         styleMask: [.borderless],
                                         backing: .buffered,
                                         defer: false)
            overlay.isOpaque = false
            overlay.backgroundColor = NSColor.black.withAlphaComponent(0.012)
            overlay.hasShadow = false
            overlay.level = .screenSaver
            overlay.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
            let view = TargetingOverlayView(frame: NSRect(origin: .zero, size: screen.frame.size))
            view.wantsLayer = true
            view.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.012).cgColor
            view.onSelect = { [weak self] point in self?.targetingDidSelect(quartzPoint: point) }
            view.onCancel = { [weak self] in self?.cancelDestroySelection(message: "这次先放过它……") }
            overlay.contentView = view
            overlay.acceptsMouseMovedEvents = true
            overlay.makeKeyAndOrderFront(nil)
            overlay.makeFirstResponder(view)
            overlay.invalidateCursorRects(for: view)
            targetingPanels.append(overlay)
        }
        NSCursor.crosshair.set()
    }

    private func closeTargetingOverlays() {
        targetingPanels.forEach { $0.orderOut(nil); $0.close() }
        targetingPanels.removeAll()
        NSCursor.arrow.set()
    }

    private func cancelDestroySelection(message: String? = nil) {
        closeTargetingOverlays()
        destroySequenceTimer?.invalidate()
        destroySequenceTimer = nil
        petView.hideDestroyConfirmation()
        petView.endAction()
        petView.endWalking()
        destroySequenceActive = false
        if let message { showBubble(message, duration: 3.2) } else { petView.hideBubble() }
    }

    private func targetingDidSelect(quartzPoint: CGPoint) {
        closeTargetingOverlays()
        guard AXIsProcessTrusted() else {
            destroySequenceActive = false
            requestAccessibilityPermission()
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { [weak self] in
            guard let self else { return }
            guard let target = self.desktopTarget(at: quartzPoint) else {
                self.cancelDestroySelection(message: "这里只能摧毁桌面上的文件或文件夹！")
                return
            }
            self.moveToDestroyTarget(target, fallbackQuartzPoint: quartzPoint)
        }
    }

    private func requestAccessibilityPermission() {
        let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary)
        showBubble("请先允许我识别桌面文件！", duration: 5.2)
        let alert = NSAlert()
        alert.messageText = "需要辅助功能权限"
        alert.informativeText = "请在“系统设置 → 隐私与安全性 → 辅助功能”中允许塔一宿（大将）桌面宠物。授权后再次选择“摧毁文件”。"
        alert.addButton(withTitle: "知道了")
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }

    private func desktopTarget(at quartzPoint: CGPoint) -> DesktopDestroyTarget? {
        let systemWide = AXUIElementCreateSystemWide()
        var hitElement: AXUIElement?
        guard AXUIElementCopyElementAtPosition(systemWide, Float(quartzPoint.x), Float(quartzPoint.y), &hitElement) == .success,
              let hitElement,
              let url = fileURL(from: hitElement) else { return nil }

        let fileURL = url.standardizedFileURL.resolvingSymlinksInPath()
        guard let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first?.standardizedFileURL.resolvingSymlinksInPath(),
              fileURL.deletingLastPathComponent().path == desktop.path,
              let values = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .isDirectoryKey]),
              values.isRegularFile == true || values.isDirectory == true else { return nil }
        return DesktopDestroyTarget(url: fileURL, frame: accessibilityFrame(from: hitElement))
    }

    private func accessibilityFrame(from element: AXUIElement) -> NSRect? {
        var current: AXUIElement? = element
        for _ in 0..<8 {
            guard let node = current else { break }
            var positionValue: CFTypeRef?
            var sizeValue: CFTypeRef?
            if AXUIElementCopyAttributeValue(node, kAXPositionAttribute as CFString, &positionValue) == .success,
               AXUIElementCopyAttributeValue(node, kAXSizeAttribute as CFString, &sizeValue) == .success,
               let positionValue, let sizeValue,
               CFGetTypeID(positionValue) == AXValueGetTypeID(),
               CFGetTypeID(sizeValue) == AXValueGetTypeID() {
                var position = CGPoint.zero
                var size = CGSize.zero
                if AXValueGetValue(positionValue as! AXValue, .cgPoint, &position),
                   AXValueGetValue(sizeValue as! AXValue, .cgSize, &size),
                   size.width > 1, size.height > 1 {
                    let primaryTop = NSScreen.screens.first(where: { $0.frame.origin == .zero })?.frame.maxY
                        ?? NSScreen.main?.frame.maxY ?? 0
                    return NSRect(x: position.x,
                                  y: primaryTop - position.y - size.height,
                                  width: size.width,
                                  height: size.height)
                }
            }
            var parentValue: CFTypeRef?
            guard AXUIElementCopyAttributeValue(node, kAXParentAttribute as CFString, &parentValue) == .success,
                  let parentValue else { break }
            current = unsafeBitCast(parentValue, to: AXUIElement.self)
        }
        return nil
    }

    private func fileURL(from element: AXUIElement) -> URL? {
        var current: AXUIElement? = element
        for _ in 0..<8 {
            guard let node = current else { break }
            for attribute in [kAXURLAttribute as String, kAXDocumentAttribute as String] {
                var value: CFTypeRef?
                if AXUIElementCopyAttributeValue(node, attribute as CFString, &value) == .success {
                    if let url = value as? URL, url.isFileURL { return url }
                    if let text = value as? String {
                        if let url = URL(string: text), url.isFileURL { return url }
                        if text.hasPrefix("/") { return URL(fileURLWithPath: text) }
                    }
                }
            }
            var parentValue: CFTypeRef?
            guard AXUIElementCopyAttributeValue(node, kAXParentAttribute as CFString, &parentValue) == .success,
                  let parentValue else { break }
            current = unsafeBitCast(parentValue, to: AXUIElement.self)
        }
        return nil
    }

    private func appKitPoint(fromQuartz point: CGPoint) -> NSPoint {
        let primaryTop = NSScreen.screens.first(where: { $0.frame.origin == .zero })?.frame.maxY
            ?? NSScreen.main?.frame.maxY ?? 0
        return NSPoint(x: point.x, y: primaryTop - point.y)
    }

    private func moveToDestroyTarget(_ target: DesktopDestroyTarget, fallbackQuartzPoint: CGPoint) {
        let url = target.url
        let targetPoint = target.frame.map { NSPoint(x: $0.midX, y: $0.midY) }
            ?? appKitPoint(fromQuartz: fallbackQuartzPoint)
        let screen = NSScreen.screens.first(where: { $0.frame.contains(targetPoint) }) ?? panel.screen ?? NSScreen.main
        guard let screen else { cancelDestroySelection(message: "我找不到这个文件在哪块屏幕上！"); return }
        let visible = screen.visibleFrame
        let placeOnLeft = targetPoint.x - visible.minX >= 335
        let facingLeft = !placeOnLeft
        var destination = panel.frame.origin
        destination.x = placeOnLeft ? targetPoint.x - 330 : targetPoint.x - 92
        destination.y = targetPoint.y - 112
        destination.x = min(max(destination.x, visible.minX), visible.maxX - panel.frame.width)
        destination.y = min(max(destination.y, visible.minY), visible.maxY - panel.frame.height)

        movePet(to: destination) { [weak self] in
            guard let self else { return }
            let started = self.petView.beginDestroyPointing(facingLeft: facingLeft) { [weak self] in
                self?.confirmDestroy(url: url, targetPoint: targetPoint, targetFrame: target.frame, facingLeft: facingLeft)
            }
            if !started {
                self.confirmDestroy(url: url, targetPoint: targetPoint, targetFrame: target.frame, facingLeft: facingLeft)
            }
        }
    }

    private func movePet(to destination: NSPoint, completion: @escaping () -> Void) {
        let start = panel.frame.origin
        let dx = destination.x - start.x
        let dy = destination.y - start.y
        guard hypot(dx, dy) > 3 else { completion(); return }
        petView.beginWalking(deltaX: dx, deltaY: dy)
        let duration = min(5.0, max(1.2, Double(hypot(dx, dy) / 190)))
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
                completion()
            }
        }
    }

    private func confirmDestroy(url: URL, targetPoint: NSPoint, targetFrame: NSRect?, facingLeft: Bool) {
        guard FileManager.default.fileExists(atPath: url.path) else {
            cancelDestroySelection(message: "咦？它已经不见了！")
            return
        }
        showBubble("oi, 就是这个吧！", duration: 30)
        petView.onConfirmDestroy = { [weak self] in
            guard let self else { return }
            self.petView.hideDestroyConfirmation()
            self.performConfirmedDestroy(url: url, targetPoint: targetPoint, targetFrame: targetFrame, facingLeft: facingLeft)
        }
        petView.onRejectDestroy = { [weak self] in
            guard let self else { return }
            self.petView.hideDestroyConfirmation()
            self.cancelDestroySelection(message: "这次先放过它……")
        }
        petView.showDestroyConfirmation()
    }

    private func performConfirmedDestroy(url: URL, targetPoint: NSPoint, targetFrame: NSRect?, facingLeft: Bool) {
        guard FileManager.default.fileExists(atPath: url.path) else {
            cancelDestroySelection(message: "咦？它已经不见了！")
            return
        }
        petView.hideBubble()
        alignKickFoot(with: targetPoint, targetFrame: targetFrame, facingLeft: facingLeft)
        petView.beginDestroyAction(named: "kick", facingLeft: facingLeft)
        destroySequenceTimer?.invalidate()
        destroySequenceTimer = Timer.scheduledTimer(withTimeInterval: 1.65, repeats: false) { [weak self] _ in
            self?.trashTarget(url: url, targetPoint: targetPoint)
        }
    }

    private func alignKickFoot(with targetPoint: NSPoint, targetFrame: NSRect?, facingLeft: Bool) {
        // kick-3/kick-4 reach their contact pose at approximately (173, 78)
        // in the 192 × 208 sprite. Convert that toe point into the PetView's
        // image frame, mirroring it when the target is on the left. The toe
        // meets the near edge of a desktop icon instead of entering its center,
        // leaving the pet's body outside the mushroom-cloud area.
        let toeXInPanel: CGFloat = facingLeft ? 133 : 287
        let toeYInPanel: CGFloat = 138
        let targetNearEdgeX: CGFloat
        if let targetFrame {
            let contactOverlap: CGFloat = 20
            targetNearEdgeX = facingLeft
                ? targetFrame.maxX - contactOverlap
                : targetFrame.minX + contactOverlap
        } else {
            targetNearEdgeX = targetPoint.x
        }
        let origin = NSPoint(x: targetNearEdgeX - toeXInPanel,
                             y: targetPoint.y - toeYInPanel)
        panel.setFrameOrigin(origin)
    }

    private func trashTarget(url: URL, targetPoint: NSPoint) {
        do {
            var resultingURL: NSURL?
            try FileManager.default.trashItem(at: url, resultingItemURL: &resultingURL)
            petView.endAction()
            playExplosion(at: targetPoint)
        } catch {
            cancelDestroySelection(message: "踢不动！没能移入废纸篓。")
        }
    }

    private func playExplosion(at targetPoint: NSPoint) {
        // Keep the blast compact so it reads as an effect at the file icon,
        // rather than competing with the 420 × 285 pet artwork.
        let size = NSSize(width: 150, height: 165)
        let origin = NSPoint(x: targetPoint.x - size.width / 2, y: targetPoint.y - size.height * 0.28)
        let effectPanel = ExplosionPanel(contentRect: NSRect(origin: origin, size: size),
                                         styleMask: [.borderless, .nonactivatingPanel],
                                         backing: .buffered,
                                         defer: false)
        effectPanel.isOpaque = false
        effectPanel.backgroundColor = .clear
        effectPanel.hasShadow = false
        effectPanel.level = .floating
        effectPanel.ignoresMouseEvents = true
        effectPanel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        let effectView = ExplosionView(frame: NSRect(origin: .zero, size: size))
        effectPanel.contentView = effectView
        explosionPanel = effectPanel
        effectView.onFinished = { [weak self, weak effectPanel] in
            effectPanel?.orderOut(nil)
            effectPanel?.close()
            self?.explosionPanel = nil
            self?.playDestroyCelebration()
        }
        // Keep the explosion above desktop content but always below the pet.
        effectPanel.level = panel.level
        effectPanel.order(.below, relativeTo: panel.windowNumber)
        effectView.play()
    }

    private func playDestroyCelebration() {
        petView.beginAction(named: "jumping")
        destroySequenceTimer?.invalidate()
        destroySequenceTimer = Timer.scheduledTimer(withTimeInterval: 2.4, repeats: false) { [weak self] _ in
            guard let self else { return }
            self.petView.endAction()
            self.destroySequenceActive = false
            self.destroySequenceTimer = nil
        }
    }

    private func walkRandomly() {
        guard !destroySequenceActive else { return }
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
        guard !destroySequenceActive else { return }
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
