//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// The purpose of the keyboard: general text, multi-line editor, dictation (speak) or an e-mail address.
enum GazeKeyboardType {
  /// General text input (the default).
  extended,

  /// Multi-line text input: adds enter and tab keys and the cursor up / down buttons.
  editor,

  /// Dictation: a reduced layout used while speech to text runs.
  speak,

  /// E-mail address input with a row of address completions.
  email,
}
