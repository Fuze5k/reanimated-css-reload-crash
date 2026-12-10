import { reloadAppAsync } from 'expo';
import { useEffect } from 'react';
import { Button, Settings, StyleSheet, Text, View } from 'react-native';
import Animated, { css } from 'react-native-reanimated';
import SlowModule from 'slow-module';

// React Native waits 10 s for Turbo Modules to be invalidated. Keep this above 10 s to crash.
const BLOCK_MS = Number(Settings.get('blockMs') ?? 12_000);

// scripts/measure.sh passes a new id for each launch, so the app reloads once without a tap.
const runId = Settings.get('runId');

const pulse = css.keyframes({
  from: { opacity: 0.2 },
  to: { opacity: 1 },
});

function blockAndReload() {
  SlowModule.block(BLOCK_MS);
  reloadAppAsync();
}

export default function App() {
  useEffect(() => {
    if (runId === undefined || Settings.get('finishedRunId') === runId) {
      return;
    }
    Settings.set({ finishedRunId: runId });
    const timeout = setTimeout(blockAndReload, 2000);
    return () => clearTimeout(timeout);
  }, []);

  return (
    <View style={styles.container}>
      <Animated.View
        style={[
          styles.box,
          {
            animationName: pulse,
            animationDuration: '500ms',
            animationIterationCount: 'infinite',
            animationDirection: 'alternate',
          },
        ]}
      />
      <Text>Tap, then wait {BLOCK_MS / 1000} seconds</Text>
      <Button title="Block the module queue and reload" onPress={blockAndReload} />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, alignItems: 'center', justifyContent: 'center', gap: 16 },
  box: { width: 80, height: 80, backgroundColor: 'tomato' },
});
