//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// How `GazePointerView` draws the pointer while the in-app snap is off (with the snap on, the snap highlight replaces the circle).
enum GazePointerType {
  /// A trail of fading past positions, helpful for calibration and debugging; the pointer can be dragged.
  history,

  /// A static circle that follows the gaze.
  passive,
}
