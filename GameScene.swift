import SceneKit
import UIKit
import AudioToolbox

final class GameScene: SCNScene, SCNSceneRendererDelegate {
    weak var gameDelegate: GameSceneDelegate?

    let cameraNode = SCNNode()
    private let worldNode = SCNNode()
    private let shipNode = SCNNode()
    private let shipGlowNode = SCNNode()
    private var obstacleNodes: [SCNNode] = []
    private var crystalNodes: [SCNNode] = []
    private var lastUpdateTime: TimeInterval = 0
    private var spawnClock: TimeInterval = 0
    private var crystalClock: TimeInterval = 0
    private var elapsed: TimeInterval = 0
    private var score = 0
    private var isRunning = false
    private var isPausedByPlayer = false
    private var isGameOver = false
    private var targetX: Float = 0
    private var playerX: Float = 0
    private var speed: Float = 8.5

    override init() {
        super.init()
        setupWorld()
        setupCamera()
        setupLighting()
        setupShip()
        setupTrack()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupWorld()
        setupCamera()
        setupLighting()
        setupShip()
        setupTrack()
    }

    private func setupWorld() {
        rootNode.addChildNode(worldNode)
        background.contents = UIColor(red: 0.015, green: 0.025, blue: 0.08, alpha: 1)
        fogStartDistance = 18
        fogEndDistance = 75
        fogColor = UIColor(red: 0.02, green: 0.04, blue: 0.13, alpha: 1)
    }

    private func setupCamera() {
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.fieldOfView = 62
        cameraNode.camera?.zFar = 120
        cameraNode.position = SCNVector3(0, 5.5, 13)
        cameraNode.eulerAngles = SCNVector3(-0.28, 0, 0)
        rootNode.addChildNode(cameraNode)
    }

    private func setupLighting() {
        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.color = UIColor(red: 0.36, green: 0.48, blue: 0.85, alpha: 1)
        rootNode.addChildNode(ambient)

        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .omni
        key.light?.color = UIColor.cyan
        key.light?.intensity = 950
        key.position = SCNVector3(0, 8, 2)
        rootNode.addChildNode(key)
    }

    private func setupShip() {
        // Procedural low-poly ship: nose, body, wings and glowing engine.
        let body = SCNCone(topRadius: 0.03, bottomRadius: 0.42, height: 1.35)
        body.radialSegmentCount = 6
        body.firstMaterial = material(color: UIColor(red: 0.15, green: 0.85, blue: 1, alpha: 1),
                                       emission: UIColor(red: 0.02, green: 0.32, blue: 0.55, alpha: 1))
        let hull = SCNNode(geometry: body)
        hull.eulerAngles.x = Float.pi / 2
        hull.position = SCNVector3(0, 0, -0.08)
        shipNode.addChildNode(hull)

        for side: Float in [-1, 1] {
            let wing = SCNBox(width: 0.95, height: 0.08, length: 0.48, chamferRadius: 0.06)
            wing.firstMaterial = material(color: UIColor(red: 0.18, green: 0.25, blue: 0.55, alpha: 1),
                                           emission: UIColor.blue.withAlphaComponent(0.35))
            let node = SCNNode(geometry: wing)
            node.position = SCNVector3(side * 0.48, -0.02, 0.18)
            node.eulerAngles.y = side * -0.16
            shipNode.addChildNode(node)
        }

        let engine = SCNCylinder(radius: 0.16, height: 0.22)
        engine.firstMaterial = material(color: .white, emission: .cyan)
        let engineNode = SCNNode(geometry: engine)
        engineNode.position = SCNVector3(0, -0.02, 0.62)
        engineNode.eulerAngles.x = Float.pi / 2
        shipNode.addChildNode(engineNode)

        let halo = SCNSphere(radius: 0.65)
        halo.segmentCount = 12
        halo.firstMaterial = material(color: UIColor.cyan.withAlphaComponent(0.08),
                                      emission: UIColor.cyan.withAlphaComponent(0.2),
                                      transparent: 0.10)
        shipGlowNode.geometry = halo
        shipGlowNode.position = SCNVector3(0, 0, 0)
        shipNode.addChildNode(shipGlowNode)

        shipNode.position = SCNVector3(0, 0, 2.2)
        worldNode.addChildNode(shipNode)
    }

    private func setupTrack() {
        let floor = SCNBox(width: 12, height: 0.15, length: 100, chamferRadius: 0)
        floor.firstMaterial = material(color: UIColor(red: 0.025, green: 0.04, blue: 0.12, alpha: 1),
                                       emission: UIColor(red: 0.02, green: 0.05, blue: 0.18, alpha: 1))
        let floorNode = SCNNode(geometry: floor)
        floorNode.position = SCNVector3(0, -1.15, -35)
        worldNode.addChildNode(floorNode)

        for x: Float in [-4.5, -2.25, 0, 2.25, 4.5] {
            let line = SCNBox(width: 0.025, height: 0.025, length: 100, chamferRadius: 0)
            line.firstMaterial = material(color: UIColor.cyan.withAlphaComponent(0.55),
                                          emission: UIColor.cyan.withAlphaComponent(0.8))
            let node = SCNNode(geometry: line)
            node.position = SCNVector3(x, -1.05, -35)
            worldNode.addChildNode(node)
        }

        for z in stride(from: 5, through: -90, by: -8) {
            let gate = SCNTorus(ringRadius: 7.5, pipeRadius: 0.035)
            gate.firstMaterial = material(color: UIColor(red: 0.32, green: 0.18, blue: 1, alpha: 1),
                                          emission: UIColor(red: 0.22, green: 0.12, blue: 0.9, alpha: 1))
            let node = SCNNode(geometry: gate)
            node.position = SCNVector3(0, 0, Float(z))
            worldNode.addChildNode(node)
        }
    }

    private func material(color: UIColor, emission: UIColor, transparent: CGFloat = 1) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = color
        m.emission.contents = emission
        m.metalness.contents = 0.55
        m.roughness.contents = 0.28
        m.transparency = transparent
        return m
    }

    func startNewRun() {
        for node in obstacleNodes + crystalNodes { node.removeFromParentNode() }
        obstacleNodes.removeAll()
        crystalNodes.removeAll()
        score = 0
        elapsed = 0
        spawnClock = 0
        crystalClock = 0
        lastUpdateTime = 0
        speed = 8.5
        playerX = 0
        targetX = 0
        shipNode.position.x = 0
        isGameOver = false
        isPausedByPlayer = false
        isRunning = true
        gameDelegate?.gameSceneDidStart(self)
    }

    func movePlayer(horizontalDelta: Float) {
        guard isRunning && !isPausedByPlayer else { return }
        targetX = max(-4.7, min(4.7, targetX + horizontalDelta))
    }

    func togglePause() {
        guard isRunning && !isGameOver else { return }
        isPausedByPlayer.toggle()
        gameDelegate?.gameSceneDidPause(self, paused: isPausedByPlayer)
        lastUpdateTime = 0
    }

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        guard isRunning, !isPausedByPlayer, !isGameOver else { return }
        let dt = lastUpdateTime == 0 ? 0 : min(time - lastUpdateTime, 0.05)
        lastUpdateTime = time
        guard dt > 0 else { return }

        elapsed += dt
        speed = min(18, 8.5 + Float(elapsed) * 0.12)
        playerX += (targetX - playerX) * min(1, Float(dt) * 10)
        shipNode.position.x = playerX
        shipNode.eulerAngles.z = (targetX - playerX) * -0.08
        shipGlowNode.scale = SCNVector3(1 + sin(Float(time) * 5) * 0.08, 1 + sin(Float(time) * 5) * 0.08, 1)

        spawnClock += dt
        crystalClock += dt
        if spawnClock > max(0.42, 1.05 - elapsed * 0.008) {
            spawnObstacle()
            spawnClock = 0
        }
        if crystalClock > 2.0 {
            spawnCrystal()
            crystalClock = 0
        }

        let travel = speed * Float(dt)
        for node in obstacleNodes + crystalNodes {
            node.position.z += travel
            node.eulerAngles.y += Float(dt) * 1.4
        }
        obstacleNodes.removeAll { node in
            if node.position.z > 15 { node.removeFromParentNode(); return true }
            return false
        }
        crystalNodes.removeAll { node in
            if node.position.z > 15 { node.removeFromParentNode(); return true }
            return false
        }

        checkCollisions()
        let newScore = Int(elapsed * 10)
        if newScore != score {
            score = newScore
            gameDelegate?.gameScene(self, didUpdateScore: score)
        }
    }

    private func spawnObstacle() {
        let width = CGFloat.random(in: 0.8...1.8)
        let geometry = SCNBox(width: width, height: CGFloat.random(in: 0.7...1.3),
                              length: 0.8, chamferRadius: 0.12)
        geometry.firstMaterial = material(color: UIColor(red: 1, green: 0.12, blue: 0.42, alpha: 1),
                                          emission: UIColor(red: 0.9, green: 0.02, blue: 0.22, alpha: 1))
        let node = SCNNode(geometry: geometry)
        node.position = SCNVector3(Float.random(in: -4.2...4.2), -0.45, -62)
        node.name = "obstacle"
        node.castsShadow = true
        worldNode.addChildNode(node)
        obstacleNodes.append(node)
    }

    private func spawnCrystal() {
        let geometry = SCNOctahedron()
        geometry.firstMaterial = material(color: UIColor(red: 0.15, green: 1, blue: 0.72, alpha: 1),
                                          emission: UIColor(red: 0.05, green: 0.8, blue: 0.5, alpha: 1))
        let node = SCNNode(geometry: geometry)
        node.scale = SCNVector3(0.42, 0.55, 0.42)
        node.position = SCNVector3(Float.random(in: -4.2...4.2), -0.2, -62)
        node.name = "crystal"
        worldNode.addChildNode(node)
        crystalNodes.append(node)
    }

    private func checkCollisions() {
        for obstacle in obstacleNodes {
            if abs(obstacle.position.z - shipNode.position.z) < 1.0 &&
                abs(obstacle.position.x - shipNode.position.x) < 0.95 {
                endRun()
                return
            }
        }
        for crystal in crystalNodes {
            if abs(crystal.position.z - shipNode.position.z) < 1.0 &&
                abs(crystal.position.x - shipNode.position.x) < 0.85 {
                crystal.removeFromParentNode()
                crystalNodes.removeAll { $0 === crystal }
                score += 25
                gameDelegate?.gameScene(self, didUpdateScore: score)
                AudioServicesPlaySystemSound(1104)
            }
        }
    }

    private func endRun() {
        guard !isGameOver else { return }
        isGameOver = true
        isRunning = false
        AudioServicesPlaySystemSound(1053)
        gameDelegate?.gameSceneDidEndRun(self, score: score)
    }
}
