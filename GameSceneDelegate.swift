import Foundation

protocol GameSceneDelegate: AnyObject {
    func gameScene(_ scene: GameScene, didUpdateScore score: Int)
    func gameSceneDidEndRun(_ scene: GameScene, score: Int)
    func gameSceneDidPause(_ scene: GameScene, paused: Bool)
    func gameSceneDidStart(_ scene: GameScene)
}
