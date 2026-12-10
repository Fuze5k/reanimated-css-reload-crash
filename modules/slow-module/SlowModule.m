#import <React/RCTBridgeModule.h>

// Stands for any native module that does slow work. It has no `methodQueue`, so
// React Native runs it on the serial queue that ReanimatedModule is invalidated on.
@interface SlowModule : NSObject <RCTBridgeModule>
@end

@implementation SlowModule

RCT_EXPORT_MODULE()

RCT_EXPORT_METHOD(block : (double)ms)
{
  NSLog(@"[slow-module] blocking for %.0f ms", ms);
  [NSThread sleepForTimeInterval:ms / 1000.0];
  NSLog(@"[slow-module] done");
}

@end
