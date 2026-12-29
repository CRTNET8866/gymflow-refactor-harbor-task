# Dependency licenses

Initial workspace depends only on packages shipped with the Flutter SDK.
Versions are pinned by `environment/app/pubspec.lock`.

| Package | Version | Source | License |
| --- | --- | --- | --- |
| flutter (SDK) | 3.27.3 | github.com/flutter/flutter | BSD-3-Clause |
| flutter_test (SDK) | 3.27.3 | github.com/flutter/flutter | BSD-3-Clause |
| dart (SDK) | 3.6.1 | github.com/dart-lang/sdk | BSD-3-Clause |
| material_color_utilities | SDK-pinned | pub.dev | Apache-2.0 |
| meta | SDK-pinned | pub.dev | BSD-3-Clause |
| collection | SDK-pinned | pub.dev | MIT |
| vector_math | SDK-pinned | pub.dev | BSD-3-Clause |
| test_api | SDK-pinned | pub.dev | BSD-3-Clause |
| matcher | SDK-pinned | pub.dev | BSD-3-Clause |

All licenses are permissive (BSD/MIT/Apache-2.0) and allow use, modification and
redistribution including AI training and evaluation with notices retained.

The base image `ghcr.io/cirruslabs/flutter:3.27.3` is a community image of the
Flutter SDK; the SDK license (BSD-3-Clause) applies.
