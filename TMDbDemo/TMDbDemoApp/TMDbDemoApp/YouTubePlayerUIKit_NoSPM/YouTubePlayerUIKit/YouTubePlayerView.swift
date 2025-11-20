import UIKit
import WebKit

class YouTubePlayerView: UIView {

    private var webView: WKWebView!
    private var videoID: String

    init(frame: CGRect = .zero, videoID: String) {
        self.videoID = videoID
        super.init(frame: frame)
        setupWebView()
        loadPlayer()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupWebView() {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        webView = WKWebView(frame: .zero, configuration: config)
        webView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(webView)

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: topAnchor),
            webView.leadingAnchor.constraint(equalTo: leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func loadPlayer() {

        guard let url = Bundle.main.url(forResource: "youtube_player", withExtension: "html") else {
            print("❌ ERROR: youtube_player.html not found in bundle!")
            return
        }

        do {
            var html = try String(contentsOf: url)

            // Insert VIDEO_ID into template
            html = html.replacingOccurrences(of: "VIDEO_ID", with: videoID)

            // ⚠️ CRITICAL FIX:
            // Use an HTTPS dummy domain so WKWebView sends a proper Referer header.
            let safeBaseURL = URL(string: "https://example.com")!

            webView.loadHTMLString(html, baseURL: safeBaseURL)

        } catch {
            print("❌ Failed to load html:", error)
        }
    }

}
