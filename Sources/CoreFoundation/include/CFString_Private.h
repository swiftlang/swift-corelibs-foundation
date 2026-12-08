/*    CFString_Private.h
    Copyright (c) 2020, Apple Inc. All rights reserved.
*/

#if !defined(__COREFOUNDATION_CFSTRING_PRIVATE__)
#define __COREFOUNDATION_CFSTRING_PRIVATE__ 1

#include "CFString.h"

CF_ASSUME_NONNULL_BEGIN
CF_EXTERN_C_BEGIN

CF_EXPORT CFStringRef _Nullable _CFStringCreateTaggedPointerString(const uint8_t *bytes, CFIndex numBytes);

// Returns a string containing the vocative case of \c givenName based on the language and region of \c locale.
// Not all languages or regions use the vocative case, so very often, this will return \c givenName as-is.
CF_EXPORT CFStringRef _Nullable _CFStringCopyVocativeCaseOfGivenName(CFStringRef givenName, CFLocaleRef locale) API_UNAVAILABLE(macos, ios, watchos, tvos);


CF_EXTERN_C_END
CF_ASSUME_NONNULL_END

#endif /* ! __COREFOUNDATION_CFSTRING_PRIVATE__ */

