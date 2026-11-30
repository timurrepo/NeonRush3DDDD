import UIKit
import SceneKit

final class GameViewController: UIViewController, GameSceneDelegate {
    private var gameView: SCNView!
    private var gameScene: GameScene!
    private let hud = HUDView()
    private let profileStore = ProfileStore()

    override var prefersStatusBarHidden: Bool { return true }
    override var shouldAutorotate: Bool { return true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { return .allButUpsideDown }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.015, green: 0.025, blue: 0.08, alpha: 1)

        gameView = SCNView(frame: view.bounds)
        gameView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        gameView.backgroundColor = view.backgroundColor
        gameView.antialiasingMode = .multisampling4X
        gameView.preferredFramesPerSecond = 60
        gameView.rendersContinuously = true
        gameView.isPlaying = true
        view.addSubview(gameView)

        gameScene = GameScene()
        gameScene.gameDelegate = self
        gameView.scene = gameScene
        gameView.pointOfView = gameScene.cameraNode
        gameView.delegate = gameScene
        gameView.isUserInteractionEnabled = true

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        gameView.addGestureRecognizer(pan)

        hud.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hud)
        NSLayoutConstraint.activate([
            hud.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hud.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hud.topAnchor.constraint(equalTo: view.topAnchor),
            hud.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        hud.onPause = { [weak self] in self?.gameScene.togglePause() }
        hud.onStart = { [weak self] in self?.gameScene.startNewRun() }
        hud.onProfile = { [weak self] in self?.showProfileEditor() }

        hud.showMenu(best: profileStore.bestScore, playerName: profileStore.playerName)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: gameView)
        let width = max(gameView.bounds.width, 1)
        gameScene.movePlayer(horizontalDelta: Float(translation.x / width) * 9.0)
        gesture.setTranslation(.zero, in: gameView)
    }

    func gameScene(_ scene: GameScene, didUpdateScore score: Int) {
        hud.updateScore(score, best: profileStore.bestScore)
    }

    func gameSceneDidEndRun(_ scene: GameScene, score: Int) {
        profileStore.record(score: score)
        hud.showGameOver(score: score, best: profileStore.bestScore)
    }

    func gameSceneDidPause(_ scene: GameScene, paused: Bool) {
        hud.setPaused(paused)
    }

    func gameSceneDidStart(_ scene: GameScene) {
        hud.showPlaying()
    }

    private func showProfileEditor() {
        let alert = UIAlertController(title: "Локальный профиль",
                                      message: "Имя хранится только на этом устройстве.",
                                      preferredStyle: .alert)
        alert.addTextField { field in
            field.placeholder = "Имя пилота"
            field.text = self.profileStore.playerName
            field.autocapitalizationType = .words
            field.returnKeyType = .done
        }
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Сохранить", style: .default) { [weak self, weak alert] _ in
            let name = alert?.textFields?.first?.text ?? ""
            self?.profileStore.playerName = name.isEmpty ? "Pilot" : name
            self?.hud.updatePlayerName(self?.profileStore.playerName ?? "Pilot")
        })
        present(alert, animated: true)
    }
}
