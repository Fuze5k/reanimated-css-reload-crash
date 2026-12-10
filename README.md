# iOS crash in `CSSEventsEmitter::invalidate()` on reload

Minimal reproduction for `react-native-reanimated` 4.7.1.

The app crashes when it reloads while a native module call blocks the Turbo Module queue for more than 10 seconds.

## Versions

| Package | Version |
| --- | --- |
| react-native-reanimated | 4.7.1 |
| react-native-worklets | 0.13.0 |
| react-native | 0.88.2 (New Architecture, Hermes) |
| expo | 58 |

Tested on the iOS 27.0 simulator (iPhone Air) with Xcode 27.1.

## Steps

1. `npm install`
2. `npx expo run:ios`
3. Tap **Block the module queue and reload**.
4. Wait 12 seconds.

**Expected:** the app reloads and keeps running.

**Actual:** the app reloads, and then crashes when the blocked call returns.

## What happens

1. `SlowModule.block(12000)` keeps the shared Turbo Module queue busy. `SlowModule` has no `methodQueue`, so it shares this queue with `ReanimatedModule`.
2. The reload asks every module to invalidate on its queue. `RCTTurboModuleManager` waits 10 seconds for that, logs `TurboModuleManager: Timed out waiting for modules to be invalidated`, and destroys the React Native runtime.
3. The blocked call returns, and `-[ReanimatedModule invalidate]` runs. `CSSEventsEmitter` releases its `jsi::Function`, which belongs to the runtime that is already gone.

The log line from step 2 goes to the system log only:

```sh
xcrun simctl spawn booted log stream --predicate 'eventMessage CONTAINS "Timed out waiting for modules"'
```

The app does not need to use CSS animations. Reanimated installs the CSS event handler when it loads.

## Measure it

With the app installed and Metro running:

```sh
./scripts/measure.sh 10 12000   # 10 launches, 12 s block
./scripts/measure.sh 10 9000    # control, below the 10 s limit
```

Crashes in 10 launches:

| Block | 4.7.1 | 4.7.1 with the fix |
| --- | --- | --- |
| 12 s | 10 | 0 |
| 9 s | 0 | 0 |

## Check the fix

```sh
(cd node_modules/react-native-reanimated && patch -p1) < fix/react-native-reanimated+4.7.1.patch
npx expo run:ios
./scripts/measure.sh 10 12000
```
