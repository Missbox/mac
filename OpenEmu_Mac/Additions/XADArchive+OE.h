//
//  XADArchive+OE.h
//  OpenEmu_Mac
//
//  Created by rainbow on 2026/1/5.
//

#import <Foundation/Foundation.h>
#import <XADMaster/XADArchive.h>

NS_ASSUME_NONNULL_BEGIN

@interface XADArchive (NSExceptionHandling)
+ (nullable XADArchive *)OE_archiveForFileAtURL:(NSURL *)url;
+ (nullable XADArchive *)OE_archiveForFileAtPath:(NSString *)path;
- (BOOL)OE_extractEntry:(int)n
                     as:(NSString *)destfile
       deferDirectories:(BOOL)defer
               dataFork:(BOOL)datafork
           resourceFork:(BOOL)resfork;
@end

NS_ASSUME_NONNULL_END
