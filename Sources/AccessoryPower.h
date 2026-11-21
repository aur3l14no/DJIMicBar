#include <IOKit/IOReturn.h>
#include <CoreFoundation/CoreFoundation.h>

// IOKit's accessory publisher is present on macOS but outside the public SDK.
typedef struct OpaqueIOPSPowerSourceID *MicPowerSourceID;
extern IOReturn IOPSCreatePowerSource(MicPowerSourceID *) __attribute__((weak_import));
extern IOReturn IOPSSetPowerSourceDetails(MicPowerSourceID, CFDictionaryRef) __attribute__((weak_import));
extern IOReturn IOPSReleasePowerSource(MicPowerSourceID) __attribute__((weak_import));

static inline bool accessoryPowerAvailable(void) {
    return IOPSCreatePowerSource && IOPSSetPowerSourceDetails && IOPSReleasePowerSource;
}
