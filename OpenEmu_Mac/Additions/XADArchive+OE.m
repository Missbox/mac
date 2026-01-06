//
//  XADArchive+OE.m
//  OpenEmu_Mac
//
//  Created by rainbow on 2026/1/5.
//

#import "XADArchive+OE.h"

@implementation XADArchive (NSExceptionHandling)
+ (XADArchive *)OE_archiveForFileAtURL:(NSURL *)url {
    return [self OE_archiveForFileAtPath:url.path];
}

+ (XADArchive *)OE_archiveForFileAtPath:(NSString *)path {
    
    XADArchive *archive;
    // @try - @catch 包裹代码 => 确保程序在遇到错误时不会直接崩溃， 而是优雅的降级处理
    // 可能出现异常的场景: path无效、权限不足、文件损坏等
    @try {
        archive = [XADArchive archiveForFile:path];
    } @catch (NSException *exception) {
        archive = nil;
    }
    return archive;
}

- (BOOL)OE_extractEntry:(int)n
                     as:(NSString *)destfile
       deferDirectories:(BOOL)defer
               dataFork:(BOOL)datafork
           resourceFork:(BOOL)resfork {
    BOOL success;
    @try {
        success = [self _extractEntry:n as:destfile deferDirectories:defer dataFork:datafork resourceFork:resfork];
    } @catch (NSException *exception) {
        success = NO;
    }
    return success;
}

@end
