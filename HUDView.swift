import UIKit

final class HUDView: UIView {
    var onPause: (() -> Void)?
    var onStart: (() -> Void)?
    var onProfile: (() -> Void)?

    private let scoreLabel = UILabel()
    private let bestLabel = UILabel()
    private let nameLabel = UILabel()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let primaryButton = UIButton(type: .system)
    private let pauseButton = UIButton(type: .system)
    private let profileButton = UIButton(type: .system)
    private let panel = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    private var overlayVisible = true

    override init(frame: CGRect) {
        super.init(frame: frame)
        buildUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        buildUI()
    }

    private func buildUI() {
        isUserInteractionEnabled = true
        scoreLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 29, weight: .heavy)
        scoreLabel.textColor = .cyan
        scoreLabel.textAlignment = .center
        scoreLabel.text = "0"

        bestLabel.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        bestLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        bestLabel.textAlignment = .center

        nameLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        nameLabel.textColor = .white
        nameLabel.text = "PILOT"

        pauseButton.setTitle("Ⅱ", for: .normal)
        pauseButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 25)
        pauseButton.tintColor = .white
        pauseButton.addTarget(self, action: #selector(pauseTapped), for: .touchUpInside)

        profileButton.setTitle("PROFILE", for: .normal)
        profileButton.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        profileButton.tintColor = .cyan
        profileButton.addTarget(self, action: #selector(profileTapped), for: .touchUpInside)

        titleLabel.text = "NEON RUSH"
        titleLabel.font = UIFont.systemFont(ofSize: 34, weight: .black)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center

        subtitleLabel.text = "3D FLIGHT SURVIVAL"
        subtitleLabel.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        subtitleLabel.textColor = .cyan
        subtitleLabel.textAlignment = .center

        primaryButton.setTitle("START FLIGHT", for: .normal)
        primaryButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .heavy)
        primaryButton.setTitleColor(.black, for: .normal)
        primaryButton.backgroundColor = .cyan
        primaryButton.layer.cornerRadius = 22
        primaryButton.addTarget(self, action: #selector(startTapped), for: .touchUpInside)

        panel.layer.cornerRadius = 24
        panel.clipsToBounds = true
        panel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(panel)

        let stack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel, nameLabel, primaryButton])
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false
        panel.contentView.addSubview(stack)

        [scoreLabel, bestLabel, pauseButton, profileButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        NSLayoutConstraint.activate([
            scoreLabel.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 10),
            scoreLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            bestLabel.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 1),
            bestLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            pauseButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -22),
            pauseButton.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 12),
            profileButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 22),
            profileButton.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 20),
            panel.centerXAnchor.constraint(equalTo: centerXAnchor),
            panel.centerYAnchor.constraint(equalTo: centerYAnchor),
            panel.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.82),
            stack.leadingAnchor.constraint(equalTo: panel.contentView.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: panel.contentView.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: panel.contentView.topAnchor, constant: 28),
            stack.bottomAnchor.constraint(equalTo: panel.contentView.bottomAnchor, constant: -28),
            primaryButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    func showMenu(best: Int, playerName: String) {
        overlayVisible = true
        panel.isHidden = false
        titleLabel.text = "NEON RUSH"
        subtitleLabel.text = "3D FLIGHT SURVIVAL"
        nameLabel.text = "PILOT  •  \(playerName.uppercased())"
        primaryButton.setTitle("START FLIGHT", for: .normal)
        scoreLabel.isHidden = true
        bestLabel.text = "BEST  \(best)"
        pauseButton.isHidden = true
        profileButton.isHidden = false
    }

    func showPlaying() {
        panel.isHidden = true
        scoreLabel.isHidden = false
        pauseButton.isHidden = false
        profileButton.isHidden = true
        scoreLabel.text = "0"
        bestLabel.text = ""
    }

    func updateScore(_ score: Int, best: Int) {
        scoreLabel.text = "\(score)"
        bestLabel.text = "BEST  \(best)"
    }

    func showGameOver(score: Int, best: Int) {
        panel.isHidden = false
        titleLabel.text = "FLIGHT OVER"
        subtitleLabel.text = "SCORE  \(score)   •   BEST  \(best)"
        nameLabel.text = "YOUR RUN HAS BEEN RECORDED"
        primaryButton.setTitle("FLY AGAIN", for: .normal)
        pauseButton.isHidden = true
        profileButton.isHidden = true
    }

    func setPaused(_ paused: Bool) {
        if paused {
            panel.isHidden = false
            titleLabel.text = "PAUSED"
            subtitleLabel.text = "TAKE A BREATHER"
            nameLabel.text = "YOUR FLIGHT IS ON HOLD"
            primaryButton.setTitle("RESUME", for: .normal)
            primaryButton.removeTarget(self, action: #selector(startTapped), for: .touchUpInside)
            primaryButton.addTarget(self, action: #selector(resumeTapped), for: .touchUpInside)
        } else {
            panel.isHidden = true
            primaryButton.removeTarget(self, action: #selector(resumeTapped), for: .touchUpInside)
            primaryButton.addTarget(self, action: #selector(startTapped), for: .touchUpInside)
        }
    }

    func updatePlayerName(_ name: String) {
        nameLabel.text = "PILOT  •  \(name.uppercased())"
    }

    @objc private func pauseTapped() { onPause?() }
    @objc private func startTapped() { onStart?() }
    @objc private func resumeTapped() { onPause?() }
    @objc private func profileTapped() { onProfile?() }
}
