import UIKit

/// 無蝦米第三方鍵盤。
/// 不需要完整取用（RequestsOpenAccess = false），完全離線，打的字不外傳。
final class KeyboardViewController: UIInputViewController {

    private enum Mode {
        case chinese   // 嘸蝦米組字
        case english   // 英文字母直接上字
        case symbols   // 數字與標點
    }

    private enum KeyAction {
        case code(String)      // 進組字的鍵（字母與 , . ' [ ]）
        case insert(String)    // 直接上字（英文、符號）
        case backspace
        case space
        case enter
        case shift
        case toggleEnglish     // 中 <-> 英
        case toggleSymbols     // 進/出符號頁
        case globe             // 切換下一個鍵盤
    }

    private struct KeyDef {
        let title: String
        let action: KeyAction
        var weight: CGFloat = 1
        var isFunction: Bool = false
        var subtitle: String = ""
    }

    private var mode: Mode = .chinese
    private var modeBeforeSymbols: Mode = .chinese
    private var shifted = false
    private var composition = ""
    private var candidates: [String] = []

    private let candidateScroll = UIScrollView()
    private let candidateStack = UIStackView()
    private let compositionLabel = UILabel()
    private let keysStack = UIStackView()
    private var heightConstraint: NSLayoutConstraint?
    private var backspaceTimer: Timer?
    private var lastLayoutWidth: CGFloat = 0

    // MARK: - 生命週期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemGray6
        setupViews()
        rebuildKeys()
        updateCandidates()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        let width = view.bounds.width
        if width > 0, abs(width - lastLayoutWidth) > 1 {
            lastLayoutWidth = width
            updateHeight()
        }
    }

    // MARK: - 版面

    private func setupViews() {
        candidateScroll.showsHorizontalScrollIndicator = false
        candidateScroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(candidateScroll)

        candidateStack.axis = .horizontal
        candidateStack.spacing = 4
        candidateStack.alignment = .center
        candidateStack.translatesAutoresizingMaskIntoConstraints = false
        candidateScroll.addSubview(candidateStack)

        compositionLabel.font = UIFont.systemFont(ofSize: 19, weight: .semibold)
        compositionLabel.textColor = UIColor.systemOrange
        compositionLabel.textAlignment = .center
        compositionLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(compositionLabel)

        keysStack.axis = .vertical
        keysStack.spacing = 8
        keysStack.distribution = .fillEqually
        keysStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(keysStack)

        NSLayoutConstraint.activate([
            compositionLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 2),
            compositionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            compositionLabel.widthAnchor.constraint(equalToConstant: 64),
            compositionLabel.heightAnchor.constraint(equalToConstant: 40),

            candidateScroll.topAnchor.constraint(equalTo: view.topAnchor, constant: 2),
            candidateScroll.leadingAnchor.constraint(equalTo: compositionLabel.trailingAnchor, constant: 4),
            candidateScroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            candidateScroll.heightAnchor.constraint(equalToConstant: 40),

            candidateStack.topAnchor.constraint(equalTo: candidateScroll.topAnchor),
            candidateStack.bottomAnchor.constraint(equalTo: candidateScroll.bottomAnchor),
            candidateStack.leadingAnchor.constraint(equalTo: candidateScroll.leadingAnchor),
            candidateStack.trailingAnchor.constraint(equalTo: candidateScroll.trailingAnchor),
            candidateStack.heightAnchor.constraint(equalTo: candidateScroll.heightAnchor),

            keysStack.topAnchor.constraint(equalTo: candidateScroll.bottomAnchor, constant: 6),
            keysStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            keysStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            keysStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -6)
        ])
        updateHeight()
    }

    /// 依螢幕寬度算鍵盤高度：iPad 寬就高一點，iPhone 橫向矮一點。
    private func updateHeight() {
        let width = view.bounds.width > 0 ? view.bounds.width : UIScreen.main.bounds.width
        let isPad = traitCollection.userInterfaceIdiom == .pad
        let keyHeight: CGFloat = isPad ? 88 : (width > 500 ? 42 : 50)
        let rowCount: CGFloat = 4
        let total = 2 + 40 + 6 + keyHeight * rowCount + 8 * (rowCount - 1) + 6
        if let existing = heightConstraint {
            existing.constant = total
        } else {
            let constraint = view.heightAnchor.constraint(equalToConstant: total)
            constraint.priority = UILayoutPriority(999)
            constraint.isActive = true
            heightConstraint = constraint
        }
    }

    // MARK: - 按鍵定義

    private func letterKeys(_ letters: String) -> [KeyDef] {
        return letters.map { KeyDef(title: String($0).uppercased(), action: .code(String($0))) }
    }

    private func rows() -> [[KeyDef]] {
        let globe = KeyDef(title: "🌐", action: .globe, weight: 1.0, isFunction: true)
        let backspace = KeyDef(title: "⌫", action: .backspace, weight: 1.4, isFunction: true)
        let enter = KeyDef(title: "⏎ Enter", action: .enter, weight: 1.4, isFunction: true)

        switch mode {
        case .chinese:
            var bottom: [KeyDef] = []
            if needsInputModeSwitchKey { bottom.append(globe) }
            bottom += [
                KeyDef(title: "英", action: .toggleEnglish, weight: 1.0, isFunction: true),
                KeyDef(title: "符", action: .toggleSymbols, weight: 1.0, isFunction: true),
                KeyDef(title: "空白", action: .space, weight: 6.5),
                KeyDef(title: "，", action: .insert("，"), weight: 0.8),
                KeyDef(title: "。", action: .insert("。"), weight: 0.8)
            ]
            if traitCollection.userInterfaceIdiom == .pad {
            } else {
                bottom.append(KeyDef(title: "", action: .insert(""), weight: 1.4, isFunction: true))
            }
            if traitCollection.userInterfaceIdiom == .pad {
                // 照原生英文鍵盤排：數字小字在 Q 排上、A 排錯開、Z 排兩邊 Shift、長空白。
                func subKeys(_ letters: String, _ subs: String) -> [KeyDef] {
                    return zip(letters, subs).map { KeyDef(title: String($0).uppercased(), action: .code(String($0)), subtitle: String($1)) }
                }
                return [
                    subKeys("qwertyuiop", "1234567890") + [
                        KeyDef(title: "⌫", action: .backspace, weight: 1.5, isFunction: true)
                    ],
                    [KeyDef(title: "", action: .insert(""), weight: 0.17, isFunction: true)]
                        + subKeys("asdfghjkl", "@#$&*()'\"") + [
                        KeyDef(title: "⏎ Enter", action: .enter, weight: 1.5, isFunction: true)
                    ],
                    [KeyDef(title: "⇧", action: .shift, weight: 1, isFunction: true)]
                        + subKeys("zxcvbnm", "%-+=/;:") + [
                        KeyDef(title: ",", action: .code(","), weight: 0.92, subtitle: "!"),
                        KeyDef(title: ".", action: .code("."), weight: 0.92, subtitle: "?"),
                        KeyDef(title: ";", action: .insert("；"), weight: 0.92),
                        KeyDef(title: "'", action: .code("'"), weight: 0.92),
                        KeyDef(title: "[", action: .code("["), weight: 0.8),
                        KeyDef(title: "]", action: .code("]"), weight: 0.8)
                    ],
                    bottom
                ]
            }
            return [
                letterKeys("qwertyuiop"),
                letterKeys("asdfghjkl"),
                letterKeys("zxcvbnm") + [
                    KeyDef(title: ",", action: .code(",")),
                    KeyDef(title: ".", action: .code(".")),
                    KeyDef(title: "'", action: .code("'")),
                    backspace
                ],
                bottom
            ]
        case .english:
            let shiftTitle = shifted ? "⇪" : "⇧"
            var bottom: [KeyDef] = []
            if needsInputModeSwitchKey { bottom.append(globe) }
            bottom += [
                KeyDef(title: "中", action: .toggleEnglish, weight: 1.0, isFunction: true),
                KeyDef(title: "符", action: .toggleSymbols, weight: 1.0, isFunction: true),
                KeyDef(title: "空白", action: .space, weight: 5.2),
                KeyDef(title: ",", action: .insert(","), weight: 0.8),
                KeyDef(title: ".", action: .insert("."), weight: 0.8),
                KeyDef(title: "", action: .insert(""), weight: 1.4, isFunction: true)
            ]
            return [
                englishLetterKeys("qwertyuiop"),
                englishLetterKeys("asdfghjkl"),
                [KeyDef(title: shiftTitle, action: .shift, weight: 1.4, isFunction: true)]
                    + englishLetterKeys("zxcvbnm") + [backspace],
                bottom
            ]
        case .symbols:
            var bottom: [KeyDef] = []
            if needsInputModeSwitchKey { bottom.append(globe) }
            bottom += [
                KeyDef(title: "中", action: .toggleEnglish, weight: 1.2, isFunction: true),
                KeyDef(title: "返回", action: .toggleSymbols, weight: 1.6, isFunction: true),
                KeyDef(title: "空白", action: .space, weight: 4.2),
                enter
            ]
            return [
                insertKeys("1234567890"),
                insertKeys("，。、？！：；「」"),
                insertKeys("『』（）…—·～") + [backspace],
                bottom
            ]
        }
    }

    private func englishLetterKeys(_ letters: String) -> [KeyDef] {
        return letters.map { letter in
            let text = shifted ? String(letter).uppercased() : String(letter)
            return KeyDef(title: String(letter).uppercased(), action: .insert(text))
        }
    }

    private func insertKeys(_ symbols: String) -> [KeyDef] {
        return symbols.map { KeyDef(title: String($0), action: .insert(String($0))) }
    }

    private func rebuildKeys() {
        actionMap.removeAll()
        for arranged in keysStack.arrangedSubviews {
            keysStack.removeArrangedSubview(arranged)
            arranged.removeFromSuperview()
        }
        for row in rows() {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = 5
            rowStack.distribution = .fill
            var firstButton: UIButton?
            for key in row {
                let button = makeButton(for: key)
                rowStack.addArrangedSubview(button)
                if let first = firstButton {
                    // 依權重分配寬度，空白鍵自然變寬，iPhone / iPad 都適用。
                    button.widthAnchor.constraint(
                        equalTo: first.widthAnchor,
                        multiplier: key.weight / (row.first?.weight ?? 1)
                    ).isActive = true
                } else {
                    firstButton = button
                }
            }
            keysStack.addArrangedSubview(rowStack)
        }
    }

    private func makeButton(for key: KeyDef) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(key.title, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: key.isFunction ? 20 : 27)
        button.setTitleColor(UIColor.label, for: .normal)
        button.backgroundColor = key.isFunction ? UIColor.systemGray4 : UIColor.systemBackground
        if !key.subtitle.isEmpty {
            let title = NSMutableAttributedString(string: key.subtitle + "\n" + key.title)
            title.addAttribute(.font, value: UIFont.systemFont(ofSize: 13), range: NSRange(location: 0, length: key.subtitle.count))
            title.addAttribute(.foregroundColor, value: UIColor.secondaryLabel, range: NSRange(location: 0, length: key.subtitle.count))
            title.addAttribute(.font, value: UIFont.systemFont(ofSize: 27), range: NSRange(location: key.subtitle.count + 1, length: key.title.count))
            button.setAttributedTitle(title, for: .normal)
            button.titleLabel?.numberOfLines = 2
            button.titleLabel?.textAlignment = .center
        }
        if key.title == "F" || key.title == "J" {
            // 基準鍵標記：像實體鍵盤 F、J 上的凸點，手指找得到位置。
            let prefix = key.subtitle.isEmpty ? "" : key.subtitle + "\n"
            let title = NSMutableAttributedString(string: prefix + key.title + "\n•")
            if !key.subtitle.isEmpty {
                title.addAttribute(.font, value: UIFont.systemFont(ofSize: 13), range: NSRange(location: 0, length: key.subtitle.count))
                title.addAttribute(.foregroundColor, value: UIColor.secondaryLabel, range: NSRange(location: 0, length: key.subtitle.count))
            }
            title.addAttribute(.font, value: UIFont.systemFont(ofSize: 27, weight: .bold),
                               range: NSRange(location: prefix.count, length: 1))
            title.addAttribute(.font, value: UIFont.systemFont(ofSize: 14, weight: .bold),
                               range: NSRange(location: prefix.count + 2, length: 1))
            title.addAttribute(.foregroundColor, value: UIColor.systemOrange,
                               range: NSRange(location: prefix.count + 2, length: 1))
            button.setAttributedTitle(title, for: .normal)
            button.titleLabel?.numberOfLines = 3
            button.titleLabel?.textAlignment = .center
            button.layer.borderWidth = 2
            button.layer.borderColor = UIColor.systemOrange.cgColor
        }
        if key.title.isEmpty {
            button.backgroundColor = .clear
            button.isEnabled = false
            button.layer.shadowOpacity = 0
        }
        button.layer.cornerRadius = 7
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.18
        button.layer.shadowOffset = CGSize(width: 0, height: 1)
        button.layer.shadowRadius = 0
        button.accessibilityLabel = key.title
        // 用 tag 以外的辦法傳動作：把動作編碼存進字典，用按鈕本身當 key。
        actionMap[ObjectIdentifier(button)] = key.action
        button.addTarget(self, action: #selector(keyTapped(_:)), for: .touchUpInside)
        if case .backspace = key.action {
            button.addTarget(self, action: #selector(backspacePressed), for: .touchDown)
            button.addTarget(self, action: #selector(backspaceReleased), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        }
        return button
    }

    private var actionMap: [ObjectIdentifier: KeyAction] = [:]

    // MARK: - 候選字列

    private func updateCandidates() {
        compositionLabel.text = composition.isEmpty ? "" : composition.uppercased()
        candidates = composition.isEmpty ? [] : BoshiamyEngine.shared.candidates(for: composition)
        for arranged in candidateStack.arrangedSubviews {
            candidateStack.removeArrangedSubview(arranged)
            arranged.removeFromSuperview()
        }
        if candidates.isEmpty {
            let hint = UILabel()
            hint.text = composition.isEmpty ? "無蝦米" : "查無此碼"
            hint.font = UIFont.systemFont(ofSize: 15)
            hint.textColor = UIColor.secondaryLabel
            candidateStack.addArrangedSubview(hint)
        } else {
            for (index, word) in candidates.enumerated() {
                let button = UIButton(type: .system)
                button.setTitle(word, for: .normal)
                button.titleLabel?.font = UIFont.systemFont(ofSize: 24)
                button.setTitleColor(index == 0 ? UIColor.systemOrange : UIColor.label, for: .normal)
                button.contentEdgeInsets = UIEdgeInsets(top: 4, left: 10, bottom: 4, right: 10)
                button.tag = index
                button.addTarget(self, action: #selector(candidateTapped(_:)), for: .touchUpInside)
                candidateStack.addArrangedSubview(button)
            }
        }
        candidateScroll.setContentOffset(.zero, animated: false)
    }

    @objc private func candidateTapped(_ sender: UIButton) {
        guard candidates.indices.contains(sender.tag) else { return }
        commit(candidates[sender.tag])
    }

    private func commit(_ word: String) {
        textDocumentProxy.insertText(word)
        composition = ""
        updateCandidates()
    }

    // MARK: - 按鍵處理

    @objc private func keyTapped(_ sender: UIButton) {
        guard let action = actionMap[ObjectIdentifier(sender)] else { return }
        handle(action)
    }

    private func handle(_ action: KeyAction) {
        switch action {
        case .code(let char):
            appendCode(char)
        case .insert(let text):
            // 符號頁點標點時，先把組字中的第一候選上字，再上標點。
            if mode == .symbols, !composition.isEmpty, let first = candidates.first {
                commit(first)
            }
            textDocumentProxy.insertText(text)
            if mode == .english, shifted {
                shifted = false
                rebuildKeys()
            }
        case .backspace:
            backspaceOnce()
        case .space:
            if mode == .chinese, !composition.isEmpty {
                if let first = candidates.first {
                    commit(first)
                }
                // 查無候選時空白不動作，避免誤上字。
            } else {
                textDocumentProxy.insertText(" ")
            }
        case .enter:
            if !composition.isEmpty {
                // 組字中按 Enter：把組字碼原樣上字。
                let raw = composition
                composition = ""
                textDocumentProxy.insertText(raw)
                updateCandidates()
            } else {
                textDocumentProxy.insertText("\n")
            }
        case .shift:
            shifted.toggle()
            rebuildKeys()
        case .toggleEnglish:
            if mode == .english {
                mode = .chinese
            } else {
                mode = .english
            }
            shifted = false
            rebuildKeys()
            updateCandidates()
        case .toggleSymbols:
            if mode == .symbols {
                mode = modeBeforeSymbols
            } else {
                modeBeforeSymbols = mode
                mode = .symbols
            }
            rebuildKeys()
            updateCandidates()
        case .globe:
            advanceToNextInputMode()
        }
    }

    private func appendCode(_ char: String) {
        if composition.count >= 4 {
            if let first = candidates.first, BoshiamyEngine.shared.hasExact(composition) {
                // 滿 4 碼且有完全符合的字：先上第一候選，再開始新組字。
                textDocumentProxy.insertText(first)
                composition = char
            } else if composition.count < 5 {
                // 4 碼還沒有字：繼續組到 5 碼。
                composition += char
            }
            else {
                // 滿 5 碼：自動上第一候選（無候選上原碼），接著組下一個，不卡住。
                textDocumentProxy.insertText(candidates.first ?? composition)
                composition = char
            }
        } else {
            composition += char
        }
        updateCandidates()
    }

    private func backspaceOnce() {
        if !composition.isEmpty {
            composition.removeLast()
            updateCandidates()
        } else {
            textDocumentProxy.deleteBackward()
        }
    }

    // 長按刪除連續刪。
    @objc private func backspacePressed() {
        backspaceTimer?.invalidate()
        backspaceTimer = Timer.scheduledTimer(withTimeInterval: 0.45, repeats: false) { [weak self] _ in
            self?.startBackspaceRepeat()
        }
    }

    private func startBackspaceRepeat() {
        backspaceTimer?.invalidate()
        backspaceTimer = Timer.scheduledTimer(withTimeInterval: 0.09, repeats: true) { [weak self] _ in
            self?.backspaceOnce()
        }
    }

    @objc private func backspaceReleased() {
        backspaceTimer?.invalidate()
        backspaceTimer = nil
    }
}
