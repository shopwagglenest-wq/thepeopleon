// by-code yuEZ
import QuickLook
import SafariServices
import UIKit
import WebKit

let adres = URL(string: Bundle.main.object(forInfoDictionaryKey: "Adres") as! String)!
let gece = UIColor(red: 31 / 255, green: 42 / 255, blue: 36 / 255, alpha: 1)

@main
final class Uygulama: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let ayar = UISceneConfiguration(name: nil, sessionRole: session.role)
        ayar.delegateClass = Sahne.self
        return ayar
    }
}

final class Sahne: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let sahne = scene as? UIWindowScene else { return }
        window = UIWindow(windowScene: sahne)
        window?.rootViewController = Ekran()
        window?.makeKeyAndVisible()
    }
}

final class Ekran: UIViewController {
    private var web: WKWebView!
    private let kopuk = UIStackView()
    private var belge: URL?

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = gece
        let ayar = WKWebViewConfiguration()
        ayar.applicationNameForUserAgent = "PeopleOnUygulama/1"
        ayar.userContentController.add(Titresim(), name: "titret")
        web = WKWebView(frame: view.bounds, configuration: ayar)
        web.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        web.isOpaque = false
        web.backgroundColor = gece
        web.scrollView.backgroundColor = gece
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.bounces = false
        web.scrollView.delegate = self
        // Yeni iOS saatin ve kameranın arkasını bulanıklaştırır; dalgalar net görünsün
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            web.scrollView.topEdgeEffect.isHidden = true
            web.scrollView.bottomEdgeEffect.isHidden = true
        }
        #endif
        web.allowsLinkPreview = false
        web.navigationDelegate = self
        web.uiDelegate = self
        view.addSubview(web)
        kopukEkrani()
        klavyeIzle()
        ac()
    }

    // Klavye harekete başlarken boyu sayfaya bildirilir, ekran klavyeyle aynı anda kayar
    private func klavyeIzle() {
        let merkez = NotificationCenter.default
        merkez.addObserver(self, selector: #selector(klavye), name: UIResponder.keyboardWillShowNotification, object: nil)
        merkez.addObserver(self, selector: #selector(klavye), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc private func klavye(_ haber: Notification) {
        let cerceve = haber.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect ?? .zero
        let boy = haber.name == UIResponder.keyboardWillHideNotification ? 0 : Int(max(0, view.bounds.maxY - view.convert(cerceve, from: nil).minY))
        web.evaluateJavaScript("window.klavyeGeliyor && klavyeGeliyor(\(boy))")
    }

    @objc private func ac() {
        kopuk.isHidden = true
        web.load(URLRequest(url: adres, timeoutInterval: 20))
    }

    // İnternet yokken görünen ekran
    private func kopukEkrani() {
        let yazi = UILabel(), dugme = UIButton(configuration: .filled(), primaryAction: UIAction { [weak self] _ in self?.ac() })
        yazi.text = NSLocalizedString("baglanti", comment: "")
        yazi.textColor = .white
        yazi.font = .preferredFont(forTextStyle: .title3)
        yazi.adjustsFontForContentSizeCategory = true
        yazi.numberOfLines = 0
        yazi.textAlignment = .center
        dugme.configuration?.title = NSLocalizedString("tekrar", comment: "")
        dugme.configuration?.baseBackgroundColor = UIColor(red: 75 / 255, green: 111 / 255, blue: 87 / 255, alpha: 1)
        dugme.configuration?.contentInsets = .init(top: 15, leading: 28, bottom: 15, trailing: 28)
        dugme.configuration?.background.cornerRadius = 15
        kopuk.axis = .vertical
        kopuk.spacing = 22
        kopuk.alignment = .center
        kopuk.addArrangedSubview(yazi)
        kopuk.addArrangedSubview(dugme)
        kopuk.translatesAutoresizingMaskIntoConstraints = false
        kopuk.isHidden = true
        view.addSubview(kopuk)
        NSLayoutConstraint.activate([
            kopuk.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            kopuk.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            kopuk.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
        ])
    }

    // Belgeler oturumla indirilir, telefonun kendi önizlemesinde açılır
    private func belgeAc(_ url: URL) {
        web.configuration.websiteDataStore.httpCookieStore.getAllCookies { cerezler in
            var istek = URLRequest(url: url)
            let uygun = cerezler.filter { url.host == $0.domain.trimmingCharacters(in: ["."]) }
            istek.allHTTPHeaderFields = HTTPCookie.requestHeaderFields(with: uygun)
            URLSession.shared.downloadTask(with: istek) { [weak self] gecici, yanit, _ in
                guard let gecici, let yanit = yanit as? HTTPURLResponse, yanit.statusCode == 200 else { return }
                let yer = FileManager.default.temporaryDirectory.appendingPathComponent(yanit.suggestedFilename ?? "belge")
                try? FileManager.default.removeItem(at: yer)
                guard (try? FileManager.default.moveItem(at: gecici, to: yer)) != nil else { return }
                DispatchQueue.main.async {
                    guard let self else { return }
                    self.belge = yer
                    let onizleme = QLPreviewController()
                    onizleme.dataSource = self
                    self.present(onizleme, animated: true)
                }
            }.resume()
        }
    }

    private func disari(_ url: URL) {
        if url.host == adres.host, url.path.hasPrefix("/panel/api/") { belgeAc(url) }
        else if ["http", "https"].contains(url.scheme) { present(SFSafariViewController(url: url), animated: true) }
        else { UIApplication.shared.open(url) }
    }
}

// Sekme değişince ve satır açılınca telefon hafifçe titrer
final class Titresim: NSObject, WKScriptMessageHandler {
    private let parmak = UISelectionFeedbackGenerator()
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) { parmak.selectionChanged() }
}

// Klavye açılırken iPhone ekranı kendiliğinden yukarı itmesin, yer değişimini uygulama yapar
extension Ekran: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView.contentOffset != .zero { scrollView.contentOffset = .zero }
    }
}

extension Ekran: WKNavigationDelegate, WKUIDelegate, QLPreviewControllerDataSource {
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url, action.targetFrame?.isMainFrame == true else { return decisionHandler(.allow) }
        if url.host == adres.host, url.path == adres.path { return decisionHandler(.allow) }
        decisionHandler(.cancel)
        disari(url)
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url { disari(url) }
        return nil
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if (error as NSError).code != NSURLErrorCancelled { kopuk.isHidden = false }
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { ac() }

    func numberOfPreviewItems(in controller: QLPreviewController) -> Int { belge == nil ? 0 : 1 }
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem { belge! as NSURL }
}
