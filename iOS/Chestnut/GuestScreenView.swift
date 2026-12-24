import MetalKit
import SwiftUI
import UIKit

struct GuestScreenView: UIViewRepresentable {
    @ObservedObject var controller: EmulatorController

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller)
    }

    func makeUIView(context: Context) -> TouchMetalView {
        let view = TouchMetalView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        view.isPaused = false
        view.enableSetNeedsDisplay = false
        view.preferredFramesPerSecond = 60
        view.colorPixelFormat = .bgra8Unorm
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        view.isMultipleTouchEnabled = true
        view.delegate = context.coordinator
        view.onTouches = { ids, phases, xs, ys in
            controller.sendTouch(ids: ids, phases: phases, xs: xs, ys: ys)
        }
        return view
    }

    func updateUIView(_ uiView: TouchMetalView, context: Context) {}

    final class Coordinator: NSObject, MTKViewDelegate {
        private let controller: EmulatorController
        private let queue: MTLCommandQueue?
        private var pipeline: MTLRenderPipelineState?
        private var sampler: MTLSamplerState?
        private var texture: MTLTexture?
        private var texWidth = 0
        private var texHeight = 0
        private var frameBuffer = [UInt8](repeating: 0, count: 1920 * 1080 * 4)
        private var lastSerial: UInt64 = 0

        init(controller: EmulatorController) {
            self.controller = controller
            let device = MTLCreateSystemDefaultDevice()
            self.queue = device?.makeCommandQueue()
            super.init()
            if let device {
                setupPipeline(device: device)
            }
        }

        private func setupPipeline(device: MTLDevice) {
            let shaderSrc = """
            #include <metal_stdlib>
            using namespace metal;
            struct VOut { float4 pos [[position]]; float2 uv; };
            vertex VOut vs_main(uint vid [[vertex_id]]) {
                float2 pos[4] = { float2(-1, 1), float2(-1, -1), float2(1, 1), float2(1, -1) };
                float2 uv[4]  = { float2(0, 0),  float2(0, 1),   float2(1, 0), float2(1, 1) };
                VOut o;
                o.pos = float4(pos[vid], 0, 1);
                o.uv = uv[vid];
                return o;
            }
            fragment float4 fs_main(VOut in [[stage_in]], texture2d<float> tex [[texture(0)]], sampler s [[sampler(0)]]) {
                return tex.sample(s, in.uv);
            }
            """
            guard let lib = try? device.makeLibrary(source: shaderSrc, options: nil),
                  let vs = lib.makeFunction(name: "vs_main"),
                  let fs = lib.makeFunction(name: "fs_main") else { return }
            let desc = MTLRenderPipelineDescriptor()
            desc.vertexFunction = vs
            desc.fragmentFunction = fs
            desc.colorAttachments[0].pixelFormat = .bgra8Unorm
            pipeline = try? device.makeRenderPipelineState(descriptor: desc)

            let sDesc = MTLSamplerDescriptor()
            sDesc.minFilter = .linear
            sDesc.magFilter = .linear
            sampler = device.makeSamplerState(descriptor: sDesc)
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

        func draw(in view: MTKView) {
            guard let device = view.device else { return }
            var meta = LtIosFrameMeta(width: 0, height: 0, stride: 0, sequence: 0)
            let copied: Int32 = frameBuffer.withUnsafeMutableBytes { raw in
                guard let base = raw.baseAddress?.assumingMemoryBound(to: UInt8.self) else { return 0 }
                return lt_ios_copy_frame(base, UInt32(raw.count), &lastSerial, &meta, nil)
            }

            if copied == 1 && meta.width > 0 && meta.height > 0 {
                let w = Int(meta.width)
                let h = Int(meta.height)
                if w != texWidth || h != texHeight || texture == nil {
                    let tDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: w, height: h, mipmapped: false)
                    tDesc.usage = [.shaderRead]
                    texture = device.makeTexture(descriptor: tDesc)
                    texWidth = w
                    texHeight = h
                    DispatchQueue.main.async {
                        self.controller.guestSize = CGSize(width: w, height: h)
                    }
                }
                if let texture {
                    frameBuffer.withUnsafeBytes { raw in
                        if let ptr = raw.baseAddress {
                            texture.replace(
                                region: MTLRegionMake2D(0, 0, w, h),
                                mipmapLevel: 0,
                                withBytes: ptr,
                                bytesPerRow: Int(meta.stride)
                            )
                        }
                    }
                }
            }

            guard let drawable = view.currentDrawable,
                  let rpd = view.currentRenderPassDescriptor,
                  let cmd = queue?.makeCommandBuffer(),
                  let enc = cmd.makeRenderCommandEncoder(descriptor: rpd) else { return }

            if let pipeline, let texture, let sampler {
                enc.setRenderPipelineState(pipeline)
                enc.setFragmentTexture(texture, index: 0)
                enc.setFragmentSamplerState(sampler, index: 0)
                enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
            }
            enc.endEncoding()
            cmd.present(drawable)
            cmd.commit()
        }
    }
}

final class TouchMetalView: MTKView {
    var onTouches: (([UInt32], [UInt32], [Double], [Double]) -> Void)?
    private var touchIds: [ObjectIdentifier: UInt32] = [:]
    private var nextId: UInt32 = 1

    private func emit(touches: Set<UITouch>, forcedPhase: UInt32? = nil) {
        let w = max(Double(bounds.width), 1.0)
        let h = max(Double(bounds.height), 1.0)
        var ids: [UInt32] = []
        var phases: [UInt32] = []
        var xs: [Double] = []
        var ys: [Double] = []

        for touch in touches {
            let key = ObjectIdentifier(touch)
            let phase: UInt32
            if let forcedPhase {
                phase = forcedPhase
            } else {
                switch touch.phase {
                case .began: phase = 0
                case .moved: phase = 1
                case .ended: phase = 2
                case .cancelled: phase = 3
                default: continue
                }
            }
            let id: UInt32
            if let existing = touchIds[key] {
                id = existing
            } else {
                id = nextId
                nextId = nextId >= 100_000 ? 1 : nextId + 1
                touchIds[key] = id
            }
            let pt = touch.location(in: self)
            ids.append(id)
            phases.append(phase)
            xs.append(min(max(Double(pt.x) / w, 0.0), 1.0))
            ys.append(min(max(Double(pt.y) / h, 0.0), 1.0))
            if phase == 2 || phase == 3 {
                touchIds.removeValue(forKey: key)
            }
        }
        if !ids.isEmpty {
            onTouches?(ids, phases, xs, ys)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { emit(touches: touches, forcedPhase: 0) }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { emit(touches: touches, forcedPhase: 1) }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { emit(touches: touches, forcedPhase: 2) }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { emit(touches: touches, forcedPhase: 3) }
}
