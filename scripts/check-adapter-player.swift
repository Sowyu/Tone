import AppKit
import MediaPlayer
// Fake now playing app for check-adapter.sh: new title, artwork and play state every 100 ms.
// usage: check-adapter-player <seconds>
let life = Double(CommandLine.arguments[1]) ?? 5
let toggle = true
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let center = MPNowPlayingInfoCenter.default()
let cc = MPRemoteCommandCenter.shared()
cc.playCommand.addTarget { _ in .success }
cc.pauseCommand.addTarget { _ in .success }
func art(_ i: Int) -> NSImage {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 600, pixelsHigh: 600, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let p = rep.bitmapData!
    for k in 0..<(600*600*4) { p[k] = UInt8(truncatingIfNeeded: (k &* 2654435761) &+ i &* 7919) }
    let img = NSImage(size: NSSize(width: 600, height: 600)); img.addRepresentation(rep); return img
}
var i = 0
Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
    i += 1
    let a = art(i)
    center.nowPlayingInfo = [
        MPMediaItemPropertyTitle: "Track \(i)", MPMediaItemPropertyArtist: "Artist",
        MPMediaItemPropertyAlbumTitle: "Album", MPMediaItemPropertyPlaybackDuration: 300.0,
        MPNowPlayingInfoPropertyElapsedPlaybackTime: Double(i) / 10,
        MPMediaItemPropertyArtwork: MPMediaItemArtwork(boundsSize: a.size) { _ in a },
    ]
    center.playbackState = (toggle && i % 2 == 0) ? .paused : .playing
}
DispatchQueue.main.asyncAfter(deadline: .now() + life) { exit(0) }
app.run()
