import Foundation

internal enum ImageLoader {
    
    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        configuration.urlCache = URLCache(memoryCapacity: 0,
                                          diskCapacity: 100_000_000,
                                          directory: FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
                                            .appendingPathComponent("DepictionKitImages"))
        return URLSession(configuration: configuration)
    }()
    
    static func data(for url: URL) async -> Data? {
        await withCheckedContinuation { continuation in
            session.dataTask(with: url) { data, _, _ in
                continuation.resume(returning: data)
            }.resume()
        }
    }
    
}
