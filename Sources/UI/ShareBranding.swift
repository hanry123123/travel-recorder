import UIKit
import CoreImage

/// Branding is drawn only into exported still images, outside the user's content.
/// The icon matches the warm folded-map AppIcon artwork.
enum ShareBranding {
    static let invitationURL = "https://testflight.apple.com/join/AFyPg72U"
    static let footerHeight: CGFloat = 160

    // Keep four quiet modules on every side; never place the logo inside the code.
    static let qrImage: UIImage? = {
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        filter.setValue(invitationURL.data(using: .utf8), forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        guard let code = filter.outputImage else { return nil }
        let extent = code.extent.insetBy(dx: -4, dy: -4)
        let white = CIImage(color: CIColor(red: 1, green: 1, blue: 1)).cropped(to: extent)
        guard let image = CIContext(options: [.useSoftwareRenderer: false])
            .createCGImage(code.composited(over: white), from: extent) else { return nil }
        return UIImage(cgImage: image, scale: 1, orientation: .up)
    }()

    /// Public within the module so the fixture can inspect the exact production QR.
    static func draw(in frame: CGRect, context: CGContext) {
        context.saveGState()
        defer { context.restoreGState() }
        let card = CGRect(x: max(frame.minX, frame.maxX-470), y: frame.minY,
                          width: min(470, frame.width), height: frame.height)
        UIColor.white.setFill()
        UIBezierPath(roundedRect: card, cornerRadius: 15).fill()
        let qrBounds = CGRect(x: card.maxX-148, y: card.midY-68, width: 136, height: 136)
        if let qr = qrImage, let cg = qr.cgImage {
            // Integer device pixels per module avoid blur at export and preview scales.
            let deviceScale = max(0.01, hypot(context.ctm.a, context.ctm.b))
            let pixelsPerModule = max(1, floor(qrBounds.width*deviceScale/CGFloat(cg.width)))
            let side = CGFloat(cg.width)*pixelsPerModule/deviceScale
            let rect = CGRect(x: (qrBounds.midX-side/2)*deviceScale,
                              y: (qrBounds.midY-side/2)*deviceScale,
                              width: side*deviceScale, height: side*deviceScale).integral
            let aligned = CGRect(x: rect.minX/deviceScale, y: rect.minY/deviceScale,
                                 width: side, height: side)
            context.interpolationQuality = .none
            qr.draw(in: aligned)
        }
        let logo = CGRect(x: card.minX+18, y: card.midY-24, width: 48, height: 48)
        drawLogo(in: logo, context: context)
        let textX = logo.maxX+12
        let textWidth = max(0, qrBounds.minX-textX-8)
        drawText("旅迹", in: CGRect(x: textX, y: card.midY-36, width: textWidth, height: 32),
                 font: .boldSystemFont(ofSize: 25), color: .black)
        let slogan = AppLanguage.english ? "Keep the journeys you take" : "走过的路，留成回忆"
        let invite = AppLanguage.english ? "Scan to try on TestFlight" : "扫码通过 TestFlight 体验"
        drawText(slogan, in: CGRect(x: textX, y: card.midY+1, width: textWidth, height: 24),
                 font: .systemFont(ofSize: 12), color: UIColor(white: 0.4, alpha: 1))
        drawText(invite, in: CGRect(x: textX, y: card.midY+24, width: textWidth, height: 30),
                 font: .systemFont(ofSize: 12), color: UIColor(white: 0.4, alpha: 1))
    }

    private static func drawText(_ value: String, in rect: CGRect, font: UIFont, color: UIColor) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byWordWrapping
        (value as NSString).draw(with: rect, options: [.usesLineFragmentOrigin, .usesFontLeading],
                                attributes: [.font: font, .foregroundColor: color, .paragraphStyle: paragraph], context: nil)
    }

    static func drawLogo(in rect: CGRect, context: CGContext) {
        context.saveGState()
        defer { context.restoreGState() }
        let corner = rect.width*0.22
        let clipPath = UIBezierPath(roundedRect: rect, cornerRadius: corner)
        clipPath.addClip()
        let bgColors = [UIColor(red: 239/255, green: 231/255, blue: 218/255, alpha: 1).cgColor,
                        UIColor(red: 228/255, green: 216/255, blue: 197/255, alpha: 1).cgColor]
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bgColors as CFArray, locations: [0, 1]) {
            context.drawLinearGradient(gradient, start: CGPoint(x: rect.minX, y: rect.minY),
                                       end: CGPoint(x: rect.maxX, y: rect.maxY), options: [])
        }
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x*rect.width, y: rect.minY + y*rect.height)
        }
        // Four-panel folded map matching the warm AppIcon artwork.
        let panels: [([CGPoint], UIColor)] = [
            ([pt(0.08, 0.22), pt(0.29, 0.14), pt(0.29, 0.79), pt(0.08, 0.87)],
             UIColor(red: 255/255, green: 251/255, blue: 244/255, alpha: 1)),
            ([pt(0.29, 0.14), pt(0.50, 0.22), pt(0.50, 0.87), pt(0.29, 0.79)],
             UIColor(red: 242/255, green: 231/255, blue: 212/255, alpha: 1)),
            ([pt(0.50, 0.22), pt(0.71, 0.14), pt(0.71, 0.79), pt(0.50, 0.87)],
             UIColor(red: 255/255, green: 251/255, blue: 244/255, alpha: 1)),
            ([pt(0.71, 0.14), pt(0.92, 0.22), pt(0.92, 0.87), pt(0.71, 0.79)],
             UIColor(red: 241/255, green: 229/255, blue: 209/255, alpha: 1))
        ]
        context.saveGState()
        context.setShadow(offset: CGSize(width: 0, height: rect.height*0.025),
                          blur: rect.width*0.06,
                          color: UIColor(red: 130/255, green: 105/255, blue: 75/255, alpha: 0.25).cgColor)
        let silhouette = UIBezierPath()
        silhouette.move(to: pt(0.08, 0.22))
        silhouette.addLine(to: pt(0.29, 0.14)); silhouette.addLine(to: pt(0.50, 0.22))
        silhouette.addLine(to: pt(0.71, 0.14)); silhouette.addLine(to: pt(0.92, 0.22))
        silhouette.addLine(to: pt(0.92, 0.87)); silhouette.addLine(to: pt(0.71, 0.79))
        silhouette.addLine(to: pt(0.50, 0.87)); silhouette.addLine(to: pt(0.29, 0.79))
        silhouette.addLine(to: pt(0.08, 0.87)); silhouette.close()
        UIColor(red: 252/255, green: 246/255, blue: 236/255, alpha: 1).setFill()
        silhouette.fill()
        context.restoreGState()
        for (verts, color) in panels {
            let path = UIBezierPath()
            path.move(to: verts[0])
            for v in verts.dropFirst() { path.addLine(to: v) }
            path.close()
            color.setFill()
            path.fill()
        }
        // Subtle terrain patches & winding cobalt-blue journey path clipped inside the folded map.
        context.saveGState()
        silhouette.addClip()
        // Soft sage-green park patches and pale sky-blue lake matching Variation A.
        UIColor(red: 213/255, green: 227/255, blue: 204/255, alpha: 0.92).setFill()
        context.fillEllipse(in: CGRect(x: rect.minX + 0.21*rect.width, y: rect.minY + 0.21*rect.height,
                                       width: 0.28*rect.width, height: 0.30*rect.height))
        context.fillEllipse(in: CGRect(x: rect.minX + 0.76*rect.width, y: rect.minY + 0.37*rect.height,
                                       width: 0.20*rect.width, height: 0.22*rect.height))
        UIColor(red: 195/255, green: 219/255, blue: 238/255, alpha: 0.95).setFill()
        context.fillEllipse(in: CGRect(x: rect.minX + 0.75*rect.width, y: rect.minY + 0.65*rect.height,
                                       width: 0.19*rect.width, height: 0.14*rect.height))
        let route = UIBezierPath()
        route.move(to: pt(0.13, 0.85))
        route.addCurve(to: pt(0.50, 0.65), controlPoint1: pt(0.19, 0.70), controlPoint2: pt(0.32, 0.68))
        route.addCurve(to: pt(0.47, 0.45), controlPoint1: pt(0.66, 0.61), controlPoint2: pt(0.62, 0.50))
        route.addCurve(to: pt(0.61, 0.39), controlPoint1: pt(0.38, 0.41), controlPoint2: pt(0.49, 0.38))
        UIColor(red: 27/255, green: 83/255, blue: 154/255, alpha: 1).setStroke()
        route.lineWidth = rect.width*0.072
        route.lineCapStyle = .round
        route.lineJoinStyle = .round
        route.stroke()
        context.restoreGState()
        // Golden four-point compass star below the pin tip.
        let sx: CGFloat = 0.615, sy: CGFloat = 0.455, sr: CGFloat = 0.036, ir: CGFloat = 0.011
        let star = UIBezierPath()
        star.move(to: pt(sx, sy - sr))
        star.addLine(to: pt(sx + ir, sy - ir)); star.addLine(to: pt(sx + sr, sy))
        star.addLine(to: pt(sx + ir, sy + ir)); star.addLine(to: pt(sx, sy + sr))
        star.addLine(to: pt(sx - ir, sy + ir)); star.addLine(to: pt(sx - sr, sy))
        star.addLine(to: pt(sx - ir, sy - ir)); star.close()
        UIColor(red: 207/255, green: 169/255, blue: 100/255, alpha: 1).setFill()
        star.fill()
        // Terracotta-vermilion location pin with white center.
        let px: CGFloat = 0.615, py: CGFloat = 0.285, pr: CGFloat = 0.056
        let pin = UIBezierPath()
        pin.move(to: pt(px, 0.39))
        pin.addCurve(to: pt(px - pr, py), controlPoint1: pt(px - pr*0.55, 0.345), controlPoint2: pt(px - pr, py + pr*0.55))
        pin.addArc(withCenter: pt(px, py), radius: pr*rect.width, startAngle: .pi, endAngle: 0, clockwise: true)
        pin.addCurve(to: pt(px, 0.39), controlPoint1: pt(px + pr, py + pr*0.55), controlPoint2: pt(px + pr*0.55, 0.345))
        pin.close()
        UIColor(red: 220/255, green: 76/255, blue: 52/255, alpha: 1).setFill()
        pin.fill()
        let holeR = pr*0.44*rect.width
        UIColor.white.setFill()
        context.fillEllipse(in: CGRect(x: pt(px, py).x - holeR, y: pt(px, py).y - holeR, width: holeR*2, height: holeR*2))
        // Subtle warm hairline border so the cream icon stays distinct on white footer cards.
        UIColor(red: 226/255, green: 212/255, blue: 192/255, alpha: 0.9).setStroke()
        clipPath.lineWidth = max(1, rect.width*0.025)
        clipPath.stroke()
    }
}
