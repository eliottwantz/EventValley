//
//  CachedAsyncImage.swift
//  EventValley
//
//  Created by Eliott on 2025-09-11.
//

import SwiftUI

struct CachedAsyncImage<Content: View>: View {
  private let url: URL?
  private let scale: CGFloat
  private let transaction: Transaction
  private let content: (AsyncImagePhase) -> Content

  @State private var phase: AsyncImagePhase = .empty
  @State private var loadTask: Task<Void, Never>?

  private init(
    url: URL?,
    scale: CGFloat = 1.0,
    transaction: Transaction = Transaction(),
    @ViewBuilder content: @escaping (AsyncImagePhase) -> Content
  ) {
    self.url = url
    self.scale = scale
    self.transaction = transaction
    self.content = content
  }

  var body: some View {
    content(phase)
      .onAppear {
        loadImage()
      }
      .onDisappear {
        loadTask?.cancel()
      }
  }

  private func loadImage() {
    loadTask?.cancel()

    guard let url = url else {
      withAnimation(transaction.animation) {
        phase = .empty
      }
      return
    }

    loadTask = Task {
      do {
        let image = try await ImageLoader.shared.load(url)
        guard !Task.isCancelled else { return }

        withAnimation(transaction.animation) {
          phase = .success(Image(uiImage: image))
        }
      } catch {
        guard !Task.isCancelled else { return }

        withAnimation(transaction.animation) {
          phase = .failure(error)
        }
      }
    }
  }
}

extension CachedAsyncImage {
  init<I: View, P: View>(
    url: URL?,
    scale: CGFloat = 1.0,
    transaction: Transaction = Transaction(),
    @ViewBuilder content: @escaping (Image) -> I,
    @ViewBuilder placeholder: @escaping () -> P
  ) where Content == _ConditionalContent<_ConditionalContent<I, Image>, P> {
    self.init(url: url, scale: scale, transaction: transaction) { phase in
      switch phase {
      case .success(let image):
        content(image)
        case .failure:
          Image(systemName: "exclamationmark.triangle")
      default:
        placeholder()
      }
    }
  }
}
