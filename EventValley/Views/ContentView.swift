//
//  ContentView.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import SwiftUI

struct ContentView: View {
  //  @Environment(ArtistViewModel.self) private var artistViewModel

  var body: some View {

    TabView {
      Tab("Artists", systemImage: "music.microphone") {
        ArtistListView()
      }
      Tab("Venues", systemImage: "mappin.and.ellipse") {
        Text("Venues view")
      }
    }

  }
}

#Preview {
  ContentView()
}
