//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// Which persisted dwell time an element uses when it has no dwell time of its own.
enum GazeDwellGroup {
  /// The default dwell time (`GazeInteractiveState.duration`).
  standard,

  /// The keyboard dwell time (`GazeInteractiveState.keyboardDuration`): keyboard keys and utility buttons.
  keyboard,
}
