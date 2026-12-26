import 'package:flutter/foundation.dart';

/// Logical empty, status, and domain visual states mapped to Asodya v3 3D assets.
enum AsodyaVisualState {
  emptyTasks('empty_tasks'),
  emptySearch('empty_search'),
  emptyTickets('empty_tickets'),
  emptyProjects('empty_projects'),
  error('error'),
  offline('offline'),
  success('success'),
  thinking('thinking'),
  loading('loading'),
  welcome('welcome'),
  security('security'),
  analytics('analytics'),
  documents('documents'),
  notifications('notifications'),
  settings('settings');

  const AsodyaVisualState(this.key);

  /// Stable snake_case identifier for registry lookup and serialization.
  final String key;

  /// Resolves a visual state from its snake_case [key], or returns null.
  static AsodyaVisualState? fromKey(String key) {
    final normalized = key.trim().toLowerCase();
    for (final state in values) {
      if (state.key == normalized) {
        return state;
      }
    }
    return null;
  }
}

/// Canonical 10-member Asodya Dual-Tone 3D cast (5 humans + 5 robots/vehicles).
enum AsodyaCastMember {
  woman('woman', 'Woman', true),
  teenager('teenager', 'Teenager', true),
  oldGuy('old_guy', 'Old Guy', true),
  blackGuy('black_guy', 'Black Guy', true),
  kid('kid', 'Kid', true),
  robot('robot', 'Humanoid Robot', false),
  drone('drone', 'Drone', false),
  miniCar('mini_car', 'Mini Car', false),
  robotDog('robot_dog', 'Robot Dog', false),
  droid('droid', 'Mini Droid', false);

  const AsodyaCastMember(this.slug, this.displayName, this.isHuman);

  /// Stable snake_case asset slug.
  final String slug;

  /// Human-readable label for accessibility and tooling.
  final String displayName;

  /// True for the 5 human cast members, false for the 5 robot and vehicle members.
  final bool isHuman;

  /// True for the 5 robot and vehicle cast members.
  bool get isRobotOrVehicle => !isHuman;
}

/// Canonical 5 expressive action and status poses for each cast member.
enum AsodyaCastPose {
  welcome('welcome'),
  thinking('thinking'),
  searching('searching'),
  success('success'),
  alert('alert');

  const AsodyaCastPose(this.key);

  /// Stable lowercase pose key.
  final String key;
}

/// Sculptural Cyberpunk 3D icon shapes staged in v0.1.0.
enum AsodyaCyber3dIconId {
  shield('shield'),
  note('note'),
  lock('lock'),
  chart('chart'),
  folder('folder');

  const AsodyaCyber3dIconId(this.key);

  /// Stable lowercase icon identifier.
  final String key;
}

/// Studio material finish paired with the active theme brightness.
enum AsodyaIconFinish {
  /// Dual-tone ceramic-white and matte-black hardware for Light Mode.
  lightDual('light'),

  /// Anodized dark titanium satin armor for Dark Mode.
  darkSatin('dark'),

  /// Refractive frosted cyber-prism glass for Dark Mode.
  darkPrism('prism');

  const AsodyaIconFinish(this.prefix);

  /// Filename prefix inside `lib/presentation/assets/cyber_3d/`.
  final String prefix;
}

/// Immutable asset descriptor resolved by [AsodyaCyber3dCatalog].
@immutable
class AsodyaCyber3dAssetRef {
  const AsodyaCyber3dAssetRef({
    required this.assetPath,
    required this.semanticLabel,
    this.packageName = AsodyaCyber3dCatalog.packageName,
    this.hasDedicatedAsset = true,
    this.aspectRatio = 1.0,
  });

  /// Package-relative asset path under `lib/presentation/assets/cyber_3d/`.
  final String assetPath;

  /// Flutter package name that owns the bundled asset.
  final String packageName;

  /// True when a dedicated render is staged for this exact slot.
  ///
  /// False when the slot resolves through a verified staged fallback pending
  /// future expanded cast batches.
  final bool hasDedicatedAsset;

  /// Accessible description for screen readers.
  final String semanticLabel;

  /// Natural width-to-height ratio of the staged transparent render.
  final double aspectRatio;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaCyber3dAssetRef &&
        other.assetPath == assetPath &&
        other.packageName == packageName &&
        other.hasDedicatedAsset == hasDedicatedAsset &&
        other.semanticLabel == semanticLabel &&
        other.aspectRatio == aspectRatio;
  }

  @override
  int get hashCode => Object.hash(
        assetPath,
        packageName,
        hasDedicatedAsset,
        semanticLabel,
        aspectRatio,
      );

  @override
  String toString() {
    return 'AsodyaCyber3dAssetRef('
        'assetPath: $assetPath, '
        'hasDedicatedAsset: $hasDedicatedAsset, '
        'aspectRatio: $aspectRatio)';
  }
}

/// Default 3D icon and floating cast pairing for an [AsodyaVisualState].
@immutable
class AsodyaVisualStateEntry {
  const AsodyaVisualStateEntry({
    required this.state,
    required this.iconId,
    required this.defaultCastMember,
    required this.defaultPose,
    required this.semanticLabel,
  });

  final AsodyaVisualState state;
  final AsodyaCyber3dIconId iconId;
  final AsodyaCastMember defaultCastMember;
  final AsodyaCastPose defaultPose;
  final String semanticLabel;
}

@immutable
class _StagedAvatarSpec {
  const _StagedAvatarSpec(this.filename, this.aspectRatio);

  final String filename;
  final double aspectRatio;
}

/// Canonical registry for Asodya v3 sculptural Cyberpunk 3D icons and
/// transparent floating 10-cast avatars.
///
/// All bundled assets live strictly under `lib/presentation/assets/cyber_3d/`.
///
/// Current v0.1.0 staging status:
/// - Sculptural 3D icons: 15 transparent WebP assets staged (5 core forms x 3
///   studio finishes: `lightDual`, `darkSatin`, `darkPrism`; zero orange brand
///   accents; target canon pack is 50+ icons across follow-up asset packs).
/// - 10-cast transparent floating avatars: 16 dedicated transparent WebP poses
///   staged across 7 cast members (`blackGuy` x 5, `droid` x 5, `woman` x 2,
///   `teenager` x 1, `robot` x 1, `drone` x 1, `robotDog` x 1). Remaining 34
///   slots across the 50-pose canon (`oldGuy`, `kid`, `miniCar`, and secondary
///   poses) are registered with `hasDedicatedAsset == false` and resolve cleanly
///   to verified staged transparent cast renders until expanded batches arrive.
abstract final class AsodyaCyber3dCatalog {
  /// Package identifier for Flutter asset resolution.
  static const String packageName = 'asodya_ui';

  /// Rule 22 compliant asset root inside the presentation layer.
  static const String assetBaseDir = 'lib/presentation/assets/cyber_3d';

  /// Width threshold in logical pixels separating compact 3D icon states
  /// (`< 520`) from medium-to-large floating 3D character states (`>= 520`).
  static const double heroBreakpoint = 520.0;

  /// Canonical target icon count in the full Asodya v3 asset system.
  static const int canonicalIconTargetCount = 50;

  /// Canonical cast member count (5 humans + 5 robots/vehicles).
  static const int canonicalCastMemberCount = 10;

  /// Canonical pose count per cast member.
  static const int canonicalPoseCount = 5;

  /// Canonical total cast pose count (`10 x 5 = 50`).
  static const int canonicalCastPoseTargetCount =
      canonicalCastMemberCount * canonicalPoseCount;

  static const Map<AsodyaVisualState, AsodyaVisualStateEntry> _stateEntries = {
    AsodyaVisualState.emptyTasks: AsodyaVisualStateEntry(
      state: AsodyaVisualState.emptyTasks,
      iconId: AsodyaCyber3dIconId.note,
      defaultCastMember: AsodyaCastMember.blackGuy,
      defaultPose: AsodyaCastPose.welcome,
      semanticLabel: 'Empty tasks state illustration',
    ),
    AsodyaVisualState.emptySearch: AsodyaVisualStateEntry(
      state: AsodyaVisualState.emptySearch,
      iconId: AsodyaCyber3dIconId.folder,
      defaultCastMember: AsodyaCastMember.robotDog,
      defaultPose: AsodyaCastPose.searching,
      semanticLabel: 'Empty search results illustration',
    ),
    AsodyaVisualState.emptyTickets: AsodyaVisualStateEntry(
      state: AsodyaVisualState.emptyTickets,
      iconId: AsodyaCyber3dIconId.note,
      defaultCastMember: AsodyaCastMember.droid,
      defaultPose: AsodyaCastPose.welcome,
      semanticLabel: 'Empty support tickets illustration',
    ),
    AsodyaVisualState.emptyProjects: AsodyaVisualStateEntry(
      state: AsodyaVisualState.emptyProjects,
      iconId: AsodyaCyber3dIconId.folder,
      defaultCastMember: AsodyaCastMember.woman,
      defaultPose: AsodyaCastPose.welcome,
      semanticLabel: 'Empty projects workspace illustration',
    ),
    AsodyaVisualState.error: AsodyaVisualStateEntry(
      state: AsodyaVisualState.error,
      iconId: AsodyaCyber3dIconId.shield,
      defaultCastMember: AsodyaCastMember.droid,
      defaultPose: AsodyaCastPose.alert,
      semanticLabel: 'Error status illustration',
    ),
    AsodyaVisualState.offline: AsodyaVisualStateEntry(
      state: AsodyaVisualState.offline,
      iconId: AsodyaCyber3dIconId.lock,
      defaultCastMember: AsodyaCastMember.blackGuy,
      defaultPose: AsodyaCastPose.alert,
      semanticLabel: 'Offline connection status illustration',
    ),
    AsodyaVisualState.success: AsodyaVisualStateEntry(
      state: AsodyaVisualState.success,
      iconId: AsodyaCyber3dIconId.shield,
      defaultCastMember: AsodyaCastMember.blackGuy,
      defaultPose: AsodyaCastPose.success,
      semanticLabel: 'Completed success status illustration',
    ),
    AsodyaVisualState.thinking: AsodyaVisualStateEntry(
      state: AsodyaVisualState.thinking,
      iconId: AsodyaCyber3dIconId.note,
      defaultCastMember: AsodyaCastMember.blackGuy,
      defaultPose: AsodyaCastPose.thinking,
      semanticLabel: 'Active thinking status illustration',
    ),
    AsodyaVisualState.loading: AsodyaVisualStateEntry(
      state: AsodyaVisualState.loading,
      iconId: AsodyaCyber3dIconId.chart,
      defaultCastMember: AsodyaCastMember.droid,
      defaultPose: AsodyaCastPose.thinking,
      semanticLabel: 'Loading progress illustration',
    ),
    AsodyaVisualState.welcome: AsodyaVisualStateEntry(
      state: AsodyaVisualState.welcome,
      iconId: AsodyaCyber3dIconId.shield,
      defaultCastMember: AsodyaCastMember.woman,
      defaultPose: AsodyaCastPose.welcome,
      semanticLabel: 'Welcome state illustration',
    ),
    AsodyaVisualState.security: AsodyaVisualStateEntry(
      state: AsodyaVisualState.security,
      iconId: AsodyaCyber3dIconId.lock,
      defaultCastMember: AsodyaCastMember.robot,
      defaultPose: AsodyaCastPose.welcome,
      semanticLabel: 'Security verification illustration',
    ),
    AsodyaVisualState.analytics: AsodyaVisualStateEntry(
      state: AsodyaVisualState.analytics,
      iconId: AsodyaCyber3dIconId.chart,
      defaultCastMember: AsodyaCastMember.teenager,
      defaultPose: AsodyaCastPose.thinking,
      semanticLabel: 'Analytics overview illustration',
    ),
    AsodyaVisualState.documents: AsodyaVisualStateEntry(
      state: AsodyaVisualState.documents,
      iconId: AsodyaCyber3dIconId.note,
      defaultCastMember: AsodyaCastMember.woman,
      defaultPose: AsodyaCastPose.thinking,
      semanticLabel: 'Documents workspace illustration',
    ),
    AsodyaVisualState.notifications: AsodyaVisualStateEntry(
      state: AsodyaVisualState.notifications,
      iconId: AsodyaCyber3dIconId.folder,
      defaultCastMember: AsodyaCastMember.drone,
      defaultPose: AsodyaCastPose.searching,
      semanticLabel: 'Notifications status illustration',
    ),
    AsodyaVisualState.settings: AsodyaVisualStateEntry(
      state: AsodyaVisualState.settings,
      iconId: AsodyaCyber3dIconId.lock,
      defaultCastMember: AsodyaCastMember.droid,
      defaultPose: AsodyaCastPose.searching,
      semanticLabel: 'Settings configuration illustration',
    ),
  };

  /// Dedicated transparent WebP renders staged in v0.1.0 keyed by `(member, pose)`.
  static const Map<(AsodyaCastMember, AsodyaCastPose), _StagedAvatarSpec>
      _dedicatedAvatars = {
    (AsodyaCastMember.blackGuy, AsodyaCastPose.welcome): _StagedAvatarSpec(
      'avatar_black_guy_welcome.webp',
      282 / 618,
    ),
    (AsodyaCastMember.blackGuy, AsodyaCastPose.searching): _StagedAvatarSpec(
      'avatar_black_guy_searching.webp',
      256 / 601,
    ),
    (AsodyaCastMember.blackGuy, AsodyaCastPose.thinking): _StagedAvatarSpec(
      'avatar_black_guy_thinking.webp',
      266 / 611,
    ),
    (AsodyaCastMember.blackGuy, AsodyaCastPose.success): _StagedAvatarSpec(
      'avatar_black_guy_success.webp',
      258 / 618,
    ),
    (AsodyaCastMember.blackGuy, AsodyaCastPose.alert): _StagedAvatarSpec(
      'avatar_black_guy_alert.webp',
      326 / 615,
    ),
    (AsodyaCastMember.droid, AsodyaCastPose.welcome): _StagedAvatarSpec(
      'avatar_droid_welcome.webp',
      241 / 337,
    ),
    (AsodyaCastMember.droid, AsodyaCastPose.searching): _StagedAvatarSpec(
      'avatar_droid_searching.webp',
      235 / 327,
    ),
    (AsodyaCastMember.droid, AsodyaCastPose.thinking): _StagedAvatarSpec(
      'avatar_droid_thinking.webp',
      254 / 333,
    ),
    (AsodyaCastMember.droid, AsodyaCastPose.success): _StagedAvatarSpec(
      'avatar_droid_success.webp',
      265 / 335,
    ),
    (AsodyaCastMember.droid, AsodyaCastPose.alert): _StagedAvatarSpec(
      'avatar_droid_alert.webp',
      225 / 335,
    ),
    (AsodyaCastMember.woman, AsodyaCastPose.welcome): _StagedAvatarSpec(
      'avatar_woman_welcome.webp',
      170 / 460,
    ),
    (AsodyaCastMember.woman, AsodyaCastPose.thinking): _StagedAvatarSpec(
      'avatar_woman_thinking.webp',
      181 / 474,
    ),
    (AsodyaCastMember.teenager, AsodyaCastPose.thinking): _StagedAvatarSpec(
      'avatar_teenager_thinking.webp',
      172 / 461,
    ),
    (AsodyaCastMember.robot, AsodyaCastPose.welcome): _StagedAvatarSpec(
      'avatar_robot_welcome.webp',
      164 / 395,
    ),
    (AsodyaCastMember.drone, AsodyaCastPose.searching): _StagedAvatarSpec(
      'avatar_drone_searching.webp',
      294 / 150,
    ),
    (AsodyaCastMember.robotDog, AsodyaCastPose.searching): _StagedAvatarSpec(
      'avatar_robot_dog_searching.webp',
      158 / 218,
    ),
  };

  /// Returns the default state mapping entry for [state].
  static AsodyaVisualStateEntry entryFor(AsodyaVisualState state) {
    return _stateEntries[state]!;
  }

  /// Selects the studio material finish for the given [brightness].
  static AsodyaIconFinish finishForBrightness(
    Brightness brightness, {
    bool preferPrismInDark = false,
  }) {
    if (brightness == Brightness.light) {
      return AsodyaIconFinish.lightDual;
    }
    return preferPrismInDark
        ? AsodyaIconFinish.darkPrism
        : AsodyaIconFinish.darkSatin;
  }

  /// Builds the exact package-relative path for a sculptural 3D icon asset.
  static String iconAssetPath(
    AsodyaCyber3dIconId iconId, {
    required Brightness brightness,
    bool preferPrismInDark = false,
  }) {
    final finish = finishForBrightness(
      brightness,
      preferPrismInDark: preferPrismInDark,
    );
    return '$assetBaseDir/icon_${finish.prefix}_${iconId.key}.webp';
  }

  /// Resolves the theme-paired sculptural 3D icon for [state].
  static AsodyaCyber3dAssetRef resolveIcon(
    AsodyaVisualState state, {
    required Brightness brightness,
    bool preferPrismInDark = false,
  }) {
    final entry = entryFor(state);
    return resolveIconById(
      entry.iconId,
      brightness: brightness,
      preferPrismInDark: preferPrismInDark,
      semanticLabel: entry.semanticLabel,
    );
  }

  /// Resolves a sculptural 3D icon directly by [iconId] and [brightness].
  static AsodyaCyber3dAssetRef resolveIconById(
    AsodyaCyber3dIconId iconId, {
    required Brightness brightness,
    bool preferPrismInDark = false,
    String? semanticLabel,
  }) {
    return AsodyaCyber3dAssetRef(
      assetPath: iconAssetPath(
        iconId,
        brightness: brightness,
        preferPrismInDark: preferPrismInDark,
      ),
      semanticLabel: semanticLabel ?? 'Cyberpunk 3D ${iconId.key} icon',
      hasDedicatedAsset: true,
      aspectRatio: 1.0,
    );
  }

  /// Returns true when a dedicated transparent render is staged for `(member, pose)`.
  static bool hasDedicatedAvatar(
    AsodyaCastMember member,
    AsodyaCastPose pose,
  ) {
    return _dedicatedAvatars.containsKey((member, pose));
  }

  /// Resolves a transparent floating 3D avatar for [member] and [pose].
  ///
  /// When a dedicated render is not yet staged for `(member, pose)`, this method
  /// returns a verified staged fallback asset with `hasDedicatedAsset: false` so
  /// callers never hit a missing asset error.
  static AsodyaCyber3dAssetRef resolveAvatar({
    required AsodyaCastMember member,
    required AsodyaCastPose pose,
    String? semanticLabel,
  }) {
    final label =
        semanticLabel ?? '${member.displayName} 3D avatar in ${pose.key} pose';
    final exact = _dedicatedAvatars[(member, pose)];
    if (exact != null) {
      return AsodyaCyber3dAssetRef(
        assetPath: '$assetBaseDir/${exact.filename}',
        semanticLabel: label,
        hasDedicatedAsset: true,
        aspectRatio: exact.aspectRatio,
      );
    }

    // Fallback 1: use a verified staged pose for the same cast member if present.
    for (final candidatePose in AsodyaCastPose.values) {
      final sameMember = _dedicatedAvatars[(member, candidatePose)];
      if (sameMember != null) {
        return AsodyaCyber3dAssetRef(
          assetPath: '$assetBaseDir/${sameMember.filename}',
          semanticLabel: label,
          hasDedicatedAsset: false,
          aspectRatio: sameMember.aspectRatio,
        );
      }
    }

    // Fallback 2: match the requested pose on the primary human or robot cast member.
    final companion =
        member.isHuman ? AsodyaCastMember.blackGuy : AsodyaCastMember.droid;
    final matched = _dedicatedAvatars[(companion, pose)]!;
    return AsodyaCyber3dAssetRef(
      assetPath: '$assetBaseDir/${matched.filename}',
      semanticLabel: label,
      hasDedicatedAsset: false,
      aspectRatio: matched.aspectRatio,
    );
  }

  /// Resolves the floating 3D avatar for [state], with optional [castMember]
  /// and [pose] overrides.
  static AsodyaCyber3dAssetRef resolveStateAvatar(
    AsodyaVisualState state, {
    AsodyaCastMember? castMember,
    AsodyaCastPose? pose,
  }) {
    final entry = entryFor(state);
    return resolveAvatar(
      member: castMember ?? entry.defaultCastMember,
      pose: pose ?? entry.defaultPose,
      semanticLabel: entry.semanticLabel,
    );
  }

  /// Number of dedicated `(member, pose)` avatar renders staged in v0.1.0.
  static int get dedicatedCastPoseCount => _dedicatedAvatars.length;

  /// Cast members that have at least one dedicated transparent render staged.
  static List<AsodyaCastMember> get stagedCastMembers {
    return AsodyaCastMember.values
        .where(
          (member) => AsodyaCastPose.values.any(
            (pose) => _dedicatedAvatars.containsKey((member, pose)),
          ),
        )
        .toList(growable: false);
  }

  /// Cast members registered as placeholder slots for follow-up asset packs.
  static List<AsodyaCastMember> get pendingCastMembers {
    final staged = stagedCastMembers.toSet();
    return AsodyaCastMember.values
        .where((member) => !staged.contains(member))
        .toList(growable: false);
  }

  /// All 15 sculptural 3D icon asset paths staged in v0.1.0.
  static Set<String> get stagedIconAssetPaths {
    return {
      for (final finish in AsodyaIconFinish.values)
        for (final iconId in AsodyaCyber3dIconId.values)
          '$assetBaseDir/icon_${finish.prefix}_${iconId.key}.webp',
    };
  }

  /// All 16 transparent floating 3D avatar asset paths staged in v0.1.0.
  static Set<String> get stagedAvatarAssetPaths {
    return {
      for (final spec in _dedicatedAvatars.values)
        '$assetBaseDir/${spec.filename}',
    };
  }

  /// Complete set of all 31 transparent WebP files staged in `cyber_3d/`.
  static Set<String> get stagedAssetPaths => {
        ...stagedIconAssetPaths,
        ...stagedAvatarAssetPaths,
      };
}
