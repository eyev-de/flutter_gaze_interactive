//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// The kind of a registered gaze element.
enum GazeElementType {
  /// Matches every kind (used when unregistering by key).
  all,

  /// A selectable element (button, key) that is activated by dwelling on it.
  selectable,

  /// A scrollable area that is scrolled by gazing at its edges.
  scrollable,

  /// A pointer view that receives the raw gaze.
  pointer,
}
