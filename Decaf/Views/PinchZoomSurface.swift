import UIKit
import SwiftUI

/// Transparent overlay that adds pinch-to-zoom to the painting image slot.
/// On gesture begin a snapshot of the slot is lifted into a UIWindow overlay
/// above the entire view hierarchy, so UIPageViewController never sees the gesture.
struct PinchZoomSurface: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        let pinch = UIPinchGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handlePinch(_:))
        )
        pinch.cancelsTouchesInView = false
        view.addGestureRecognizer(pinch)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    // MARK: - Coordinator

    final class Coordinator: NSObject {
        private var overlayWindow: UIWindow?
        private var zoomView: UIView?
        private var originalFrame: CGRect = .zero

        @objc func handlePinch(_ gr: UIPinchGestureRecognizer) {
            guard let sourceView = gr.view else { return }
            switch gr.state {
            case .began:
                beginZoom(sourceView: sourceView, recognizer: gr)
            case .changed:
                updateZoom(recognizer: gr)
            case .ended, .cancelled, .failed:
                endZoom()
            default:
                break
            }
        }

        // MARK: Phases

        private func beginZoom(sourceView: UIView, recognizer: UIPinchGestureRecognizer) {
            // Cancel any in-flight snap-back so a rapid re-pinch starts cleanly.
            if let existing = overlayWindow {
                existing.layer.removeAllAnimations()
                existing.isHidden = true
                overlayWindow = nil
                zoomView = nil
            }

            guard let windowScene = sourceView.window?.windowScene,
                  let keyWindow = windowScene.windows.first(where: { $0.isKeyWindow })
            else { return }

            let frame = sourceView.convert(sourceView.bounds, to: nil)
            originalFrame = frame

            guard let snapshot = makeSnapshot(window: keyWindow, rect: frame) else { return }

            // Full-screen overlay window — above everything, no interaction of its own.
            let overlay = UIWindow(windowScene: windowScene)
            overlay.windowLevel = .alert + 1
            overlay.backgroundColor = .clear
            overlay.isUserInteractionEnabled = false
            overlay.frame = windowScene.screen.bounds

            // Zoom view sits at the original image-slot position; clipsToBounds = false
            // lets the painting grow beyond that rect as scale increases.
            let zv = UIView(frame: frame)
            zv.clipsToBounds = false
            let iv = UIImageView(image: snapshot)
            iv.frame = zv.bounds
            iv.contentMode = .scaleAspectFill
            zv.addSubview(iv)
            overlay.addSubview(zv)

            // isHidden = false, NOT makeKeyAndVisible(), to avoid stealing key-window status.
            overlay.isHidden = false
            overlayWindow = overlay
            zoomView = zv
        }

        private func updateZoom(recognizer: UIPinchGestureRecognizer) {
            guard let zv = zoomView else { return }
            let scale = max(recognizer.scale, 0.1)
            // Keep the pixel under the pinch centroid stationary while scaling.
            // centroid is in window coords, which equal screen coords for a full-screen window.
            let centroid = recognizer.location(in: nil)
            let dx = centroid.x - originalFrame.midX
            let dy = centroid.y - originalFrame.midY
            zv.transform = CGAffineTransform(scaleX: scale, y: scale)
                .concatenating(CGAffineTransform(translationX: dx * (1 - scale),
                                                 y: dy * (1 - scale)))
        }

        private func endZoom() {
            guard let zv = zoomView, let overlay = overlayWindow else { return }
            zoomView = nil
            UIView.animate(
                withDuration: 0.45,
                delay: 0,
                usingSpringWithDamping: 0.72,
                initialSpringVelocity: 0.3,
                options: [],
                animations: { zv.transform = .identity },
                completion: { _ in
                    overlay.isHidden = true
                    self.overlayWindow = nil
                }
            )
        }

        // MARK: Snapshot

        private func makeSnapshot(window: UIWindow, rect: CGRect) -> UIImage? {
            let renderer = UIGraphicsImageRenderer(size: rect.size)
            return renderer.image { _ in
                // drawHierarchy reliably captures GPU-composited SwiftUI content.
                window.drawHierarchy(
                    in: CGRect(x: -rect.origin.x, y: -rect.origin.y,
                               width: window.bounds.width, height: window.bounds.height),
                    afterScreenUpdates: false
                )
            }
        }
    }
}
