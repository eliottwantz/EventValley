//
//  EventValleyApp.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import SwiftUI

@main
struct EventValleyApp: App {
  @State private var artistViewModel = ArtistViewModel()
  @State private var venueViewModel = VenueViewModel()

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environment(artistViewModel)
        .environment(venueViewModel)
    }
  }
}
