//
//  ViewController.swift
//  ExampleApp
//
//  Created by Andromeda on 01/08/2021.
//

import UIKit
import SafariServices
import DepictionKit

class DepictionViewController: UIViewController {
    
    private let url: URL
    private lazy var depictionView = NativeDepictionView(theme: NativeDepictionTheme(textColor: .label, separatorColor: .separator), delegate: self)
    private let scrollView = UIScrollView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    init(url: URL) {
        self.url = url
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        view.addSubview(scrollView)
        view.addSubview(loadingIndicator)
        scrollView.addSubview(depictionView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            
            depictionView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            depictionView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            depictionView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            depictionView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            depictionView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        load()
    }
    
    private func load() {
        loadingIndicator.startAnimating()
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            let result = Result {
                if let error { throw error }
                return try JSONDecoder().decode(NativeDepiction.self, from: data ?? Data())
            }
            DispatchQueue.main.async {
                self?.didLoad(result)
            }
        }.resume()
    }
    
    private func didLoad(_ result: Result<NativeDepiction, any Error>) {
        switch result {
        case .success(let depiction):
            depictionView.depiction = depiction
        case .failure(let error):
            loadingIndicator.stopAnimating()
            show(title: "Error Loading Depiction", message: String(describing: error))
        }
    }
    
    private func show(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .cancel))
        present(alert, animated: true)
    }
    
}

extension DepictionViewController: NativeDepictionDelegate {
    
    func depictionView(_ depictionView: NativeDepictionView, handle action: DepictionAction) -> Bool {
        switch action {
        case .openURL(let url, let external):
            if external {
                UIApplication.shared.open(url)
            } else {
                present(SFSafariViewController(url: url), animated: true)
            }
        case .openDepiction(let url):
            navigationController?.pushViewController(DepictionViewController(url: url), animated: true)
        default:
            show(title: "Action", message: String(describing: action))
        }
        return true
    }
    
    func depictionViewDidFinishLayout(_ depictionView: NativeDepictionView) {
        loadingIndicator.stopAnimating()
        navigationController?.navigationBar.tintColor = depictionView.effectiveTintColor
    }
    
}
