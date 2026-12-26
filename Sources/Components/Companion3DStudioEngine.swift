import SwiftUI
import SceneKit
import UIKit

enum CompanionAnimCommand: Equatable {
    case idle
    case poke(Int)
    case celebrate(Int)
    case feed(Int)
}

struct Companion3DStudioView: UIViewRepresentable {
    let profile: CompanionProfile
    let customUSDZURL: URL?
    let themeMode: AppThemeMode
    let animCommand: CompanionAnimCommand
    var onTapCharacter: (() -> Void)? = nil

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.backgroundColor = .clear
        scnView.antialiasingMode = .multisampling4X
        scnView.allowsCameraControl = true
        scnView.defaultCameraController.interactionMode = .orbitTurntable
        scnView.defaultCameraController.inertiaEnabled = true
        scnView.defaultCameraController.maximumVerticalAngle = 42
        scnView.defaultCameraController.minimumVerticalAngle = -10
        scnView.autoenablesDefaultLighting = false

        let scene = SCNScene()
        scnView.scene = scene

        // 影棚级柔光箱环境贴图（IBL）— 彻底告别发灰塑料感
        scene.lightingEnvironment.contents = generateSoftboxIBL()
        scene.lightingEnvironment.intensity = 1.25

        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.fieldOfView = 34
        cameraNode.camera?.wantsHDR = true
        cameraNode.camera?.exposureOffset = 0.1
        cameraNode.position = SCNVector3(0, 0.58, 4.45)
        cameraNode.look(at: SCNVector3(0, 0.32, 0))
        scene.rootNode.addChildNode(cameraNode)

        // 影棚主柔光 + 侧逆鎏金轮廓光
        let keyLight = SCNNode()
        keyLight.light = SCNLight()
        keyLight.light?.type = .directional
        keyLight.light?.intensity = 950
        keyLight.light?.color = UIColor(red: 1.0, green: 0.96, blue: 0.90, alpha: 1)
        keyLight.light?.castsShadow = true
        keyLight.light?.shadowRadius = 6
        keyLight.light?.shadowColor = UIColor.black.withAlphaComponent(0.32)
        keyLight.position = SCNVector3(2.8, 4.8, 3.8)
        keyLight.look(at: SCNVector3(0, 0.3, 0))
        scene.rootNode.addChildNode(keyLight)

        let rimLight = SCNNode()
        rimLight.light = SCNLight()
        rimLight.light?.type = .directional
        rimLight.light?.intensity = 620
        rimLight.light?.color = UIColor(red: 0.96, green: 0.84, blue: 0.62, alpha: 1)
        rimLight.position = SCNVector3(-2.5, 3.2, -3.8)
        rimLight.look(at: SCNVector3(0, 0.4, 0))
        scene.rootNode.addChildNode(rimLight)

        // 玄石云纹哑光底座 + 细鎏金圈
        let pedestal = SCNCylinder(radius: 0.96, height: 0.15)
        pedestal.firstMaterial = ceramicMaterial(UIColor(red: 0.15, green: 0.15, blue: 0.17, alpha: 1), roughness: 0.48)
        let pedestalNode = SCNNode(geometry: pedestal)
        pedestalNode.position = SCNVector3(0, -0.78, 0)
        scene.rootNode.addChildNode(pedestalNode)

        let goldRing = SCNTorus(ringRadius: 0.96, pipeRadius: 0.016)
        goldRing.firstMaterial = metallicGoldMaterial()
        let ringNode = SCNNode(geometry: goldRing)
        ringNode.position = SCNVector3(0, -0.71, 0)
        scene.rootNode.addChildNode(ringNode)

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        scnView.addGestureRecognizer(tap)

        context.coordinator.scnView = scnView
        context.coordinator.rebuild(profile: profile, usdzURL: customUSDZURL)
        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        context.coordinator.parent = self
        if context.coordinator.lastProfile != profile || context.coordinator.lastUSDZURL != customUSDZURL {
            context.coordinator.rebuild(profile: profile, usdzURL: customUSDZURL)
        }
        if context.coordinator.lastCommand != animCommand {
            context.coordinator.lastCommand = animCommand
            context.coordinator.performCommand(animCommand)
        }
    }

    /// 程序生成影棚柔光箱 IBL 环境反射图
    private func generateSoftboxIBL() -> UIImage {
        let size = CGSize(width: 256, height: 128)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let colors = [
                UIColor(red: 0.96, green: 0.93, blue: 0.88, alpha: 1).cgColor,
                UIColor(red: 0.52, green: 0.50, blue: 0.48, alpha: 1).cgColor,
                UIColor(red: 0.18, green: 0.17, blue: 0.19, alpha: 1).cgColor
            ] as CFArray
            let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 0.5, 1.0])!
            cg.drawLinearGradient(grad, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: size.height), options: [])
            // 左右柔光箱高光块
            cg.setFillColor(UIColor(white: 1.0, alpha: 0.88).cgColor)
            cg.fill(CGRect(x: 34, y: 12, width: 64, height: 32))
            cg.fill(CGRect(x: 162, y: 16, width: 54, height: 28))
        }
    }

    private func ceramicMaterial(_ color: UIColor, roughness: CGFloat = 0.56, metalness: CGFloat = 0.04) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = color
        m.roughness.contents = roughness
        m.metalness.contents = metalness
        return m
    }

    private func metallicGoldMaterial() -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = UIColor(red: 0.88, green: 0.72, blue: 0.34, alpha: 1)
        m.roughness.contents = 0.24
        m.metalness.contents = 0.88
        return m
    }

    final class Coordinator: NSObject {
        var parent: Companion3DStudioView
        weak var scnView: SCNView?
        var lastProfile: CompanionProfile?
        var lastUSDZURL: URL?
        var lastCommand: CompanionAnimCommand = .idle
        var characterRoot: SCNNode?
        var headNode: SCNNode?
        var tailNode: SCNNode?
        var leftEyeNode: SCNNode?
        var rightEyeNode: SCNNode?

        init(_ parent: Companion3DStudioView) { self.parent = parent }

        private func ceramic(_ color: UIColor, roughness: CGFloat = 0.56) -> SCNMaterial {
            let m = SCNMaterial()
            m.lightingModel = .physicallyBased
            m.diffuse.contents = color
            m.roughness.contents = roughness
            m.metalness.contents = 0.03
            return m
        }

        private func gold() -> SCNMaterial {
            let m = SCNMaterial()
            m.lightingModel = .physicallyBased
            m.diffuse.contents = UIColor(red: 0.90, green: 0.74, blue: 0.34, alpha: 1)
            m.roughness.contents = 0.22
            m.metalness.contents = 0.90
            return m
        }

        private func glossy(_ color: UIColor) -> SCNMaterial {
            let m = SCNMaterial()
            m.lightingModel = .physicallyBased
            m.diffuse.contents = color
            m.roughness.contents = 0.10
            m.metalness.contents = 0.12
            return m
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            performJump(excited: false)
            parent.onTapCharacter?()
        }

        func performCommand(_ cmd: CompanionAnimCommand) {
            switch cmd {
            case .idle: break
            case .poke: performJump(excited: false)
            case .celebrate: performJump(excited: true)
            case .feed: performWiggle()
            }
        }

        func rebuild(profile: CompanionProfile, usdzURL: URL?) {
            lastProfile = profile
            lastUSDZURL = usdzURL
            guard let root = scnView?.scene?.rootNode else { return }
            characterRoot?.removeFromParentNode()

            let rig = SCNNode()
            rig.position = SCNVector3(0, -0.70, 0)

            // 优先加载外挂 .usdz 高精手办模型
            if let url = usdzURL, let importedScene = try? SCNScene(url: url, options: nil) {
                let container = SCNNode()
                for child in importedScene.rootNode.childNodes {
                    container.addChildNode(child.clone())
                }
                let (minB, maxB) = container.boundingBox
                let height = max(0.001, maxB.y - minB.y)
                let scale = Float(1.62) / height
                container.scale = SCNVector3(scale, scale, scale)
                container.position = SCNVector3(
                    -((minB.x + maxB.x) * 0.5) * scale,
                    -minB.y * scale,
                    -((minB.z + maxB.z) * 0.5) * scale
                )
                rig.addChildNode(container)
                root.addChildNode(rig)
                characterRoot = rig
                headNode = nil
                tailNode = nil
                leftEyeNode = nil
                rightEyeNode = nil
                startLivingAnimations(isPet: false, isDog: false)
                return
            }

            let primaryColor = CompanionPalette.primarySwatches[profile.primaryColorIndex % CompanionPalette.primarySwatches.count].uiColor
            let outfitColor = CompanionPalette.outfitSwatches[profile.outfitColorIndex % CompanionPalette.outfitSwatches.count].uiColor

            if profile.character.isPet {
                buildNewChinesePetRig(into: rig, character: profile.character, furColor: primaryColor, collarColor: outfitColor, accessory: profile.accessory)
            } else {
                buildNewChineseFigureRig(into: rig, character: profile.character, hairColor: primaryColor, robeColor: outfitColor, accessory: profile.accessory)
            }

            root.addChildNode(rig)
            characterRoot = rig
            startLivingAnimations(isPet: profile.character.isPet, isDog: profile.character.isDog)
        }

        // MARK: - 精修新中式 3D 神明 & 国风人物（财神/幸运女神/月老/天官/小橘/阿星）
        private func buildNewChineseFigureRig(into rig: SCNNode, character: CompanionCharacter, hairColor: UIColor, robeColor: UIColor, accessory: CompanionAccessory) {
            let skin = UIColor(red: 0.99, green: 0.88, blue: 0.81, alpha: 1)
            let creamTrim = UIColor(red: 0.95, green: 0.91, blue: 0.84, alpha: 1)
            let cinnabar = UIColor(red: 0.74, green: 0.19, blue: 0.15, alpha: 1)

            // 锦袍下摆（圆锥台，呈现陶瓷潮玩雕塑感）
            let robe = SCNCone(topRadius: 0.24, bottomRadius: 0.42, height: 0.84)
            robe.firstMaterial = ceramic(robeColor, roughness: 0.58)
            let robeNode = SCNNode(geometry: robe)
            robeNode.position = SCNVector3(0, 0.44, 0)
            rig.addChildNode(robeNode)

            // 鎏金腰带
            let belt = SCNTorus(ringRadius: 0.29, pipeRadius: 0.042)
            belt.firstMaterial = gold()
            let beltNode = SCNNode(geometry: belt)
            beltNode.position = SCNVector3(0, 0.56, 0)
            rig.addChildNode(beltNode)

            // 云肩/衣领滚边
            let collar = SCNTorus(ringRadius: 0.26, pipeRadius: 0.055)
            collar.firstMaterial = ceramic(creamTrim, roughness: 0.62)
            let collarNode = SCNNode(geometry: collar)
            collarNode.position = SCNVector3(0, 0.82, 0)
            rig.addChildNode(collarNode)

            // 双袖与圆润小手
            for side: Float in [-1, 1] {
                let sleeve = SCNCapsule(capRadius: 0.10, height: 0.34)
                sleeve.firstMaterial = ceramic(robeColor, roughness: 0.58)
                let sNode = SCNNode(geometry: sleeve)
                sNode.position = SCNVector3(side * 0.33, 0.62, 0.10)
                sNode.eulerAngles = SCNVector3(0.45, 0, side * 0.38)
                rig.addChildNode(sNode)

                let hand = SCNSphere(radius: 0.085)
                hand.firstMaterial = ceramic(skin, roughness: 0.54)
                let hNode = SCNNode(geometry: hand)
                hNode.position = SCNVector3(side * 0.20, 0.56, 0.28)
                rig.addChildNode(hNode)
            }

            // 角色专属手持法宝（财神金元宝 / 幸运女神玉如意 / 月老红线轴 / 天官令牌）
            if character == .caishen {
                let ingot = SCNSphere(radius: 0.16)
                ingot.firstMaterial = gold()
                let iNode = SCNNode(geometry: ingot)
                iNode.scale = SCNVector3(1.4, 0.72, 0.85)
                iNode.position = SCNVector3(0, 0.58, 0.34)
                rig.addChildNode(iNode)
                let ingotTop = SCNSphere(radius: 0.085)
                ingotTop.firstMaterial = gold()
                let itNode = SCNNode(geometry: ingotTop)
                itNode.position = SCNVector3(0, 0.66, 0.34)
                rig.addChildNode(itNode)
            } else if character == .fortuna {
                let ruyi = SCNCapsule(capRadius: 0.035, height: 0.44)
                ruyi.firstMaterial = gold()
                let rNode = SCNNode(geometry: ruyi)
                rNode.eulerAngles = SCNVector3(0.2, 0, 0.72)
                rNode.position = SCNVector3(0.02, 0.60, 0.34)
                rig.addChildNode(rNode)
            } else if character == .yuelao {
                let spool = SCNCylinder(radius: 0.08, height: 0.16)
                spool.firstMaterial = ceramic(cinnabar, roughness: 0.5)
                let spNode = SCNNode(geometry: spool)
                spNode.position = SCNVector3(0, 0.58, 0.34)
                rig.addChildNode(spNode)
            } else if character == .tianguan {
                let tablet = SCNBox(width: 0.16, height: 0.32, length: 0.04, chamferRadius: 0.02)
                tablet.firstMaterial = gold()
                let tNode = SCNNode(geometry: tablet)
                tNode.position = SCNVector3(0, 0.62, 0.35)
                rig.addChildNode(tNode)
            }

            // Q版陶瓷质感圆头
            let headGroup = SCNNode()
            headGroup.position = SCNVector3(0, 1.24, 0)

            let headSphere = SCNSphere(radius: 0.44)
            headSphere.firstMaterial = ceramic(skin, roughness: 0.52)
            headGroup.addChildNode(SCNNode(geometry: headSphere))

            let (eL, eR) = addEyes(to: headGroup, y: -0.02, z: 0.39, spacing: 0.16, radius: 0.078)
            leftEyeNode = eL
            rightEyeNode = eR

            // 腮红
            for side: Float in [-1, 1] {
                let blush = SCNSphere(radius: 0.058)
                blush.firstMaterial = ceramic(UIColor(red: 0.98, green: 0.56, blue: 0.56, alpha: 0.62), roughness: 0.75)
                let bNode = SCNNode(geometry: blush)
                bNode.scale = SCNVector3(1.25, 0.6, 0.25)
                bNode.position = SCNVector3(side * 0.24, -0.10, 0.36)
                headGroup.addChildNode(bNode)
            }

            // 财神 / 月老专属福气胡须
            if character == .caishen || character == .yuelao {
                let beardColor = character == .yuelao ? UIColor(white: 0.94, alpha: 1) : UIColor(white: 0.16, alpha: 1)
                let beard = SCNCone(topRadius: 0.11, bottomRadius: 0.01, height: 0.20)
                beard.firstMaterial = ceramic(beardColor, roughness: 0.65)
                let bNode = SCNNode(geometry: beard)
                bNode.position = SCNVector3(0, -0.26, 0.36)
                headGroup.addChildNode(bNode)
            }

            // 头发与官帽/发髻造型
            let hairCap = SCNSphere(radius: 0.47)
            hairCap.firstMaterial = ceramic(hairColor, roughness: 0.54)
            let hBack = SCNNode(geometry: hairCap)
            hBack.position = SCNVector3(0, 0.05, -0.05)
            headGroup.addChildNode(hBack)

            if character == .caishen {
                // 财神官帽 + 鎏金翅
                let hat = SCNCylinder(radius: 0.38, height: 0.28)
                hat.firstMaterial = ceramic(cinnabar, roughness: 0.48)
                let hatNode = SCNNode(geometry: hat)
                hatNode.position = SCNVector3(0, 0.42, 0)
                headGroup.addChildNode(hatNode)

                let brim = SCNTorus(ringRadius: 0.39, pipeRadius: 0.04)
                brim.firstMaterial = gold()
                let brNode = SCNNode(geometry: brim)
                brNode.position = SCNVector3(0, 0.30, 0)
                headGroup.addChildNode(brNode)

                for side: Float in [-1, 1] {
                    let wing = SCNBox(width: 0.28, height: 0.12, length: 0.04, chamferRadius: 0.05)
                    wing.firstMaterial = ceramic(cinnabar, roughness: 0.48)
                    let wNode = SCNNode(geometry: wing)
                    wNode.position = SCNVector3(side * 0.48, 0.34, 0)
                    headGroup.addChildNode(wNode)
                }
            } else if character == .fortuna || character == .xiaoju {
                // 仙女/国风双丸子发髻 + 朱砂发带
                for side: Float in [-1, 1] {
                    let bun = SCNSphere(radius: 0.17)
                    bun.firstMaterial = ceramic(hairColor, roughness: 0.54)
                    let bunNode = SCNNode(geometry: bun)
                    bunNode.position = SCNVector3(side * 0.34, 0.40, -0.02)
                    headGroup.addChildNode(bunNode)

                    let ribbon = SCNTorus(ringRadius: 0.16, pipeRadius: 0.028)
                    ribbon.firstMaterial = ceramic(cinnabar, roughness: 0.5)
                    let rNode = SCNNode(geometry: ribbon)
                    rNode.position = SCNVector3(side * 0.34, 0.36, -0.02)
                    headGroup.addChildNode(rNode)
                }
            } else if character == .yuelao || character == .axing || character == .tianguan {
                // 顶髻 + 鎏金发冠
                let topBun = SCNSphere(radius: 0.16)
                topBun.firstMaterial = ceramic(hairColor, roughness: 0.56)
                let tbNode = SCNNode(geometry: topBun)
                tbNode.position = SCNVector3(0, 0.50, -0.02)
                headGroup.addChildNode(tbNode)

                let pin = SCNCapsule(capRadius: 0.022, height: 0.48)
                pin.firstMaterial = gold()
                let pNode = SCNNode(geometry: pin)
                pNode.eulerAngles = SCNVector3(0, 0, Float.pi / 2)
                pNode.position = SCNVector3(0, 0.50, -0.02)
                headGroup.addChildNode(pNode)
            }

            attachAccessory(accessory, to: headGroup, isPet: false)
            rig.addChildNode(headGroup)
            headNode = headGroup
            tailNode = nil
        }

        // MARK: - 新中式瑞兽萌宠（招福柴犬 / 锦鲤布偶猫）
        private func buildNewChinesePetRig(into rig: SCNNode, character: CompanionCharacter, furColor: UIColor, collarColor: UIColor, accessory: CompanionAccessory) {
            let cream = UIColor(red: 0.97, green: 0.94, blue: 0.89, alpha: 1)
            let pink = UIColor(red: 0.96, green: 0.66, blue: 0.70, alpha: 1)

            let body = SCNCapsule(capRadius: 0.35, height: 0.70)
            body.firstMaterial = ceramic(furColor, roughness: 0.62)
            let bodyNode = SCNNode(geometry: body)
            bodyNode.position = SCNVector3(0, 0.42, 0)
            rig.addChildNode(bodyNode)

            let belly = SCNSphere(radius: 0.27)
            belly.firstMaterial = ceramic(cream, roughness: 0.68)
            let bellyNode = SCNNode(geometry: belly)
            bellyNode.scale = SCNVector3(0.92, 1.05, 0.55)
            bellyNode.position = SCNVector3(0, 0.40, 0.23)
            rig.addChildNode(bellyNode)

            let collar = SCNTorus(ringRadius: 0.30, pipeRadius: 0.05)
            collar.firstMaterial = ceramic(collarColor, roughness: 0.45)
            let collarNode = SCNNode(geometry: collar)
            collarNode.position = SCNVector3(0, 0.74, 0.02)
            rig.addChildNode(collarNode)

            let bell = SCNSphere(radius: 0.075)
            bell.firstMaterial = gold()
            let bellNode = SCNNode(geometry: bell)
            bellNode.position = SCNVector3(0, 0.69, 0.34)
            rig.addChildNode(bellNode)

            let tailPivot = SCNNode()
            tailPivot.position = SCNVector3(0, 0.24, -0.32)
            if character.isCat {
                let tail = SCNCapsule(capRadius: 0.065, height: 0.56)
                tail.firstMaterial = ceramic(furColor, roughness: 0.62)
                let tNode = SCNNode(geometry: tail)
                tNode.position = SCNVector3(0, 0.24, -0.10)
                tNode.eulerAngles = SCNVector3(-0.35, 0, 0)
                tailPivot.addChildNode(tNode)
            } else {
                let tail = SCNTorus(ringRadius: 0.14, pipeRadius: 0.065)
                tail.firstMaterial = ceramic(furColor, roughness: 0.62)
                let tNode = SCNNode(geometry: tail)
                tNode.eulerAngles = SCNVector3(0, Float.pi / 2, 0)
                tNode.position = SCNVector3(0, 0.14, -0.08)
                tailPivot.addChildNode(tNode)
            }
            rig.addChildNode(tailPivot)
            tailNode = tailPivot

            let headGroup = SCNNode()
            headGroup.position = SCNVector3(0, 1.15, 0.02)

            let headSphere = SCNSphere(radius: 0.44)
            headSphere.firstMaterial = ceramic(furColor, roughness: 0.60)
            let hMesh = SCNNode(geometry: headSphere)
            hMesh.scale = SCNVector3(1.06, 0.96, 1.0)
            headGroup.addChildNode(hMesh)

            let muzzle = SCNSphere(radius: 0.18)
            muzzle.firstMaterial = ceramic(cream, roughness: 0.65)
            let mNode = SCNNode(geometry: muzzle)
            mNode.scale = SCNVector3(1.35, 0.85, 0.85)
            mNode.position = SCNVector3(0, -0.11, 0.34)
            headGroup.addChildNode(mNode)

            let nose = SCNSphere(radius: 0.055)
            nose.firstMaterial = glossy(character.isCat ? pink : UIColor(white: 0.12, alpha: 1))
            let nNode = SCNNode(geometry: nose)
            nNode.position = SCNVector3(0, -0.06, 0.47)
            headGroup.addChildNode(nNode)

            let (eL, eR) = addEyes(to: headGroup, y: 0.04, z: 0.39, spacing: 0.17, radius: 0.076)
            leftEyeNode = eL
            rightEyeNode = eR

            for side: Float in [-1, 1] {
                let ear = SCNCone(topRadius: 0.025, bottomRadius: 0.13, height: 0.30)
                ear.firstMaterial = ceramic(furColor, roughness: 0.62)
                let eNode = SCNNode(geometry: ear)
                eNode.position = SCNVector3(side * 0.28, 0.42, 0)
                eNode.eulerAngles = SCNVector3(0.08, 0, -side * 0.28)
                headGroup.addChildNode(eNode)
            }

            attachAccessory(accessory, to: headGroup, isPet: true)
            rig.addChildNode(headGroup)
            headNode = headGroup
        }

        private func addEyes(to head: SCNNode, y: Float, z: Float, spacing: Float, radius: CGFloat) -> (SCNNode, SCNNode) {
            var nodes: [SCNNode] = []
            for side: Float in [-1, 1] {
                let group = SCNNode()
                group.position = SCNVector3(side * spacing, y, z)
                let eye = SCNSphere(radius: radius)
                eye.firstMaterial = glossy(UIColor(red: 0.10, green: 0.09, blue: 0.11, alpha: 1))
                let eNode = SCNNode(geometry: eye)
                eNode.scale = SCNVector3(1.0, 1.12, 0.55)
                group.addChildNode(eNode)

                let spark = SCNSphere(radius: radius * 0.34)
                spark.firstMaterial = ceramic(.white, roughness: 0.1)
                let sNode = SCNNode(geometry: spark)
                sNode.position = SCNVector3(Float(radius * 0.25), Float(radius * 0.32), Float(radius * 0.45))
                group.addChildNode(sNode)

                head.addChildNode(group)
                nodes.append(group)
            }
            return (nodes[0], nodes[1])
        }

        private func attachAccessory(_ accessory: CompanionAccessory, to head: SCNNode, isPet: Bool) {
            let topY: Float = isPet ? 0.48 : 0.62
            switch accessory {
            case .none: break
            case .goldIngot:
                let ingot = SCNSphere(radius: 0.14)
                ingot.firstMaterial = gold()
                let n = SCNNode(geometry: ingot)
                n.scale = SCNVector3(1.3, 0.7, 0.8)
                n.position = SCNVector3(0, topY, 0)
                head.addChildNode(n)
            case .jadeRuyi:
                let ring = SCNTorus(ringRadius: 0.22, pipeRadius: 0.032)
                ring.firstMaterial = gold()
                let n = SCNNode(geometry: ring)
                n.position = SCNVector3(0, topY, 0)
                head.addChildNode(n)
            case .headphones:
                let band = SCNTorus(ringRadius: 0.48, pipeRadius: 0.042)
                band.firstMaterial = ceramic(UIColor(white: 0.18, alpha: 1), roughness: 0.35)
                let bNode = SCNNode(geometry: band)
                bNode.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)
                bNode.position = SCNVector3(0, 0.06, 0)
                head.addChildNode(bNode)
            case .sunglasses:
                for side: Float in [-1, 1] {
                    let lens = SCNBox(width: 0.22, height: 0.13, length: 0.04, chamferRadius: 0.03)
                    lens.firstMaterial = glossy(UIColor(white: 0.08, alpha: 1))
                    let lNode = SCNNode(geometry: lens)
                    lNode.position = SCNVector3(side * 0.16, isPet ? 0.04 : -0.02, 0.45)
                    head.addChildNode(lNode)
                }
            case .pigeonHat:
                let pBody = SCNSphere(radius: 0.20)
                pBody.firstMaterial = ceramic(UIColor(red: 0.60, green: 0.64, blue: 0.70, alpha: 1), roughness: 0.7)
                let pb = SCNNode(geometry: pBody)
                pb.position = SCNVector3(0, topY + 0.04, 0)
                head.addChildNode(pb)
            }
        }

        private func startLivingAnimations(isPet: Bool, isDog: Bool) {
            guard let rig = characterRoot else { return }
            let up = SCNAction.scale(to: 1.022, duration: 1.5)
            up.timingMode = .easeInEaseOut
            let down = SCNAction.scale(to: 0.992, duration: 1.5)
            down.timingMode = .easeInEaseOut
            rig.runAction(.repeatForever(.sequence([up, down])))

            if let head = headNode {
                let tL = SCNAction.rotateTo(x: 0.02, y: -0.12, z: 0.05, duration: 1.8)
                tL.timingMode = .easeInEaseOut
                let tR = SCNAction.rotateTo(x: -0.02, y: 0.12, z: -0.05, duration: 1.8)
                tR.timingMode = .easeInEaseOut
                head.runAction(.repeatForever(.sequence([tL, SCNAction.wait(duration: 1.0), tR, SCNAction.wait(duration: 1.0)])))
            }

            for eye in [leftEyeNode, rightEyeNode].compactMap({ $0 }) {
                eye.runAction(.repeatForever(.sequence([
                    SCNAction.wait(duration: 3.0, withRange: 1.5),
                    SCNAction.scale(to: 0.12, duration: 0.07),
                    SCNAction.scale(to: 1.0, duration: 0.09)
                ])))
            }

            if let tail = tailNode {
                let speed = isDog ? 0.18 : 0.75
                let wagL = SCNAction.rotateTo(x: 0, y: 0.38, z: 0, duration: speed)
                let wagR = SCNAction.rotateTo(x: 0, y: -0.38, z: 0, duration: speed)
                tail.runAction(.repeatForever(.sequence([wagL, wagR])))
            }
        }

        private func performJump(excited: Bool) {
            guard let rig = characterRoot else { return }
            let up = SCNAction.moveBy(x: 0, y: excited ? 0.44 : 0.25, z: 0, duration: 0.18)
            up.timingMode = .easeOut
            let down = SCNAction.moveBy(x: 0, y: excited ? -0.44 : -0.25, z: 0, duration: 0.22)
            down.timingMode = .easeIn
            let spin = SCNAction.rotateBy(x: 0, y: excited ? CGFloat.pi * 2 : 0.30, z: 0, duration: excited ? 0.45 : 0.18)
            let reset = SCNAction.rotateTo(x: 0, y: 0, z: 0, duration: 0.20)
            if excited {
                rig.runAction(.group([.sequence([up, down]), spin]))
            } else {
                rig.runAction(.sequence([.group([up, spin]), .group([down, reset])]))
            }
        }

        private func performWiggle() {
            guard let rig = characterRoot else { return }
            rig.runAction(.sequence([
                SCNAction.rotateBy(x: 0, y: 0, z: 0.14, duration: 0.10),
                SCNAction.rotateBy(x: 0, y: 0, z: -0.28, duration: 0.14),
                SCNAction.rotateBy(x: 0, y: 0, z: 0.14, duration: 0.10)
            ]))
        }
    }
}
