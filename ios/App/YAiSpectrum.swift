import Foundation

/// Спектр для визуализации: БПФ 1024 точки → 32 полосы 40 Гц…16 кГц, 30 раз в секунду. Формулы — как в YAiDsp.java.
final class YAiSpectrum {
    static let size = 1024
    static let bars = 32
    private let rate: Double
    private var ring = [Float](repeating: 0, count: size)
    private var pos = 0
    private var since = 0
    private let every: Int
    private let window: [Double]

    init(sampleRate: Double) {
        rate = sampleRate
        every = max(1, Int(sampleRate / 30))
        window = (0..<YAiSpectrum.size).map { 0.5 - 0.5 * cos(2 * Double.pi * Double($0) / Double(YAiSpectrum.size - 1)) }
    }

    /// Каналы → готовые кадры спектра (обычно несколько на один буфер)
    func feed(_ channels: [UnsafePointer<Float>], frames: Int) -> [[Double]] {
        var out: [[Double]] = []
        guard !channels.isEmpty else { return out }
        let k = 1 / Float(channels.count)
        for f in 0..<frames {
            var mono: Float = 0
            for c in channels { mono += c[f] }
            ring[pos] = mono * k
            pos = (pos + 1) & (YAiSpectrum.size - 1)
            since += 1
            if since >= every {
                since = 0
                out.append(compute())
            }
        }
        return out
    }

    private func compute() -> [Double] {
        let n = YAiSpectrum.size
        var re = [Double](repeating: 0, count: n)
        var im = [Double](repeating: 0, count: n)
        for i in 0..<n { re[i] = Double(ring[(pos + i) & (n - 1)]) * window[i] }
        YAiSpectrum.fft(&re, &im)
        let bin = rate / Double(n)
        let lo = log(40.0), hi = log(min(16000, rate / 2 - bin))
        return (0..<YAiSpectrum.bars).map { b in
            let count = Double(YAiSpectrum.bars)
            let from = max(1, Int(floor(exp(lo + (hi - lo) * Double(b) / count) / bin)))
            let to = max(from + 1, Int(ceil(exp(lo + (hi - lo) * Double(b + 1) / count) / bin)))
            var peak = 0.0
            for i in from..<min(to, n / 2) { peak = max(peak, hypot(re[i], im[i])) }
            let db = 20 * log10(peak / (Double(n) / 4) + 1e-9)
            return (max(0, min(1, (db + 60) / 60)) * 100).rounded() / 100
        }
    }

    private static func fft(_ re: inout [Double], _ im: inout [Double]) {
        let n = re.count
        var j = 0
        for i in 1..<n {
            var bit = n >> 1
            while j & bit != 0 {
                j ^= bit
                bit >>= 1
            }
            j ^= bit
            if i < j {
                re.swapAt(i, j)
                im.swapAt(i, j)
            }
        }
        var len = 2
        while len <= n {
            let ang = -2 * Double.pi / Double(len)
            let wr = cos(ang), wi = sin(ang)
            var i = 0
            while i < n {
                var cr = 1.0, ci = 0.0
                for k in 0..<(len / 2) {
                    let a = i + k, b = i + k + len / 2
                    let xr = re[b] * cr - im[b] * ci, xi = re[b] * ci + im[b] * cr
                    re[b] = re[a] - xr
                    im[b] = im[a] - xi
                    re[a] += xr
                    im[a] += xi
                    let t = cr * wr - ci * wi
                    ci = cr * wi + ci * wr
                    cr = t
                }
                i += len
            }
            len <<= 1
        }
    }
}
