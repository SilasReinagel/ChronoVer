// Run on macOS: swift -module-cache-path /tmp/chronover-swift-cache scripts/render-assets.swift
import AppKit
let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("dist")
func color(_ hex: UInt32) -> NSColor { NSColor(srgbRed: CGFloat((hex >> 16) & 255)/255, green: CGFloat((hex >> 8) & 255)/255, blue: CGFloat(hex & 255)/255, alpha: 1) }
let ink = color(0x171b18), paper = color(0xf8f9f7), accent = color(0xba3b14), muted = color(0x59615a)
func image(_ name: String, _ width: Int, _ height: Int, draw: () -> Void) {
  let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil, pixelsWide:width, pixelsHigh:height, bitsPerSample:8, samplesPerPixel:4, hasAlpha:true, isPlanar:false, colorSpaceName:.deviceRGB, bytesPerRow:width*4, bitsPerPixel:32)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:bitmap)
  let transform = NSAffineTransform(); transform.translateX(by:0,yBy:CGFloat(height)); transform.scaleX(by:1,yBy:-1); transform.concat()
  NSGraphicsContext.current?.imageInterpolation = .high
  draw()
  NSGraphicsContext.restoreGraphicsState()
  try! bitmap.representation(using:.png, properties:[:])!.write(to:root.appendingPathComponent(name))
}
func rect(_ x: CGFloat,_ y: CGFloat,_ w: CGFloat,_ h: CGFloat,_ fill: NSColor) { fill.setFill(); NSBezierPath(rect:NSRect(x:x,y:y,width:w,height:h)).fill() }
func text(_ value: String,_ x: CGFloat,_ y: CGFloat,_ size: CGFloat,_ fill: NSColor,_ mono: Bool = false) {
  let font = mono ? NSFont.monospacedSystemFont(ofSize:size,weight:.regular) : (NSFont(name:"HelveticaNeue",size:size) ?? NSFont.systemFont(ofSize:size))
  let context = NSGraphicsContext.current!; context.saveGraphicsState()
  let transform = NSAffineTransform(); transform.translateX(by:x,yBy:y + size * 1.2); transform.scaleX(by:1,yBy:-1); transform.concat()
  (value as NSString).draw(at:.zero,withAttributes:[.font:font,.foregroundColor:fill])
  context.restoreGraphicsState()
}
func mark(_ size: CGFloat) {
  ink.setFill(); NSBezierPath(roundedRect:NSRect(x:0,y:0,width:size,height:size),xRadius:size*0.22,yRadius:size*0.22).fill()
  let c = size/64
  let p = NSBezierPath(); p.move(to:NSPoint(x:49*c,y:18*c)); p.curve(to:NSPoint(x:12*c,y:24*c),controlPoint1:NSPoint(x:34*c,y:-1*c),controlPoint2:NSPoint(x:17*c,y:6*c)); p.curve(to:NSPoint(x:50*c,y:47*c),controlPoint1:NSPoint(x:1*c,y:51*c),controlPoint2:NSPoint(x:31*c,y:69*c)); p.lineWidth=5*c; paper.setStroke();p.stroke()
  let hands = NSBezierPath();hands.move(to:NSPoint(x:32*c,y:18*c));hands.line(to:NSPoint(x:32*c,y:32*c));hands.line(to:NSPoint(x:43*c,y:38*c));hands.lineWidth=5*c;hands.stroke()
  color(0xee7950).setFill();NSBezierPath(ovalIn:NSRect(x:46*c,y:7*c,width:12*c,height:12*c)).fill()
}
image("favicon.png",32,32){mark(32)}
image("apple-touch-icon.png",180,180){mark(180)}
image("og.png",1200,630){
  rect(0,0,1200,630,paper)
  text("ChronoVer",64,40,28,ink)
  text("UTC TIMESTAMP VERSIONING",760,48,16,muted,true)
  rect(64,100,1072,1,color(0xdce0da))
  text("Know when.",60,139,88,ink)
  text("Keep moving.",60,236,88,accent)
  text("Timestamp versioning for software that moves fast.",64,363,25,muted)
  rect(64,445,1072,105,.white)
  rect(64,445,1072,1,color(0xdce0da))
  rect(64,549,1072,1,color(0xdce0da))
  text("2026.12.05.00.45.53.",88,464,45,ink,true)
  let prefix = "2026.12.05.00.45.53."
  let prefixWidth = (prefix as NSString).size(withAttributes:[.font:NSFont.monospacedSystemFont(ofSize:45,weight:.regular)]).width
  text("123",88 + prefixWidth,464,45,accent,true)
  text("ALWAYS UTC",945,484,17,muted,true)
  text("An open specification for humans and agents.",64,579,18,muted)
}
