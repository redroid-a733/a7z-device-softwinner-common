/*
 * Copyright (C) 2014 The Android Open Source Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

#include <unistd.h>
#include <string.h>
#include <stdlib.h>
#include <fcntl.h>
#include <errno.h>
#include <android-base/logging.h>

#include "Utils.h"
#include "BurnUfsBoot.h"
#include "mmc.h"
#include "private_boot0.h"
#include "private_toc.h"

#define DEVNODE_PATH_UFS "/dev/block/sda"

#define SECTOR_SIZE 512
/*Normal boot 0 and boot 1 */
#define UFS_BOOT0_SECTOR_START   16
#define UFS_BOOT0_SIZE_KBYTES    32

#define UFS_UBOOT_SECTOR_START_PRE   38192
#define UFS_UBOOT_SECTOR_START   32800
#define UFS_UBOOT_SIZE_KBYTES    1024

/*TOC0 : sector 16 - 256*/
#define UFS_TOC0_SECTOR_START   16
#define UFS_TOC0_SIZE_KBYTES    120
#define UFS_TOC0_BACKUP_SECTOR_START 2064

/*TOC1 : sector 32800 - 40960 */
#define UFS_TOC1_SECTOR_START   32800
#define UFS_TOC1_SIZE_KBYTES    4080
#define UFS_TOC1_BACKUP_SECTOR_START 24576

static int ufs_boot0_start , ufs_boot0_len;
static int ufs_boot1_start , ufs_boot1_len;
static int ufs_boot1_start_pre , ufs_boot1_len_pre;
static int ufs_boot0_backup_start, ufs_boot1_backup_start;

static void ufsBootInit(void)
{
    static int inited = 0;

    if (inited == 1)
        return ;
    LOG(INFO) << "check_soc_is_secure()=" << check_soc_is_secure();
    printf("check_soc_is_secure()=%d\n", check_soc_is_secure());
    if (check_soc_is_secure()) { //secure
        ufs_boot0_start  =   UFS_TOC0_SECTOR_START *  SECTOR_SIZE;
        ufs_boot0_len    =   UFS_TOC0_SIZE_KBYTES * 1024;
        ufs_boot1_start  =   UFS_TOC1_SECTOR_START * SECTOR_SIZE ;
        ufs_boot1_len    =   UFS_TOC1_SIZE_KBYTES * 1024;
        ufs_boot0_backup_start = UFS_TOC0_BACKUP_SECTOR_START *  SECTOR_SIZE;
        ufs_boot1_backup_start = UFS_TOC1_BACKUP_SECTOR_START * SECTOR_SIZE;
    } else {
        ufs_boot0_start  =   UFS_BOOT0_SECTOR_START *  SECTOR_SIZE;
        ufs_boot0_len    =   UFS_BOOT0_SIZE_KBYTES * 1024;
        ufs_boot1_start  =   UFS_UBOOT_SECTOR_START * SECTOR_SIZE ;
        ufs_boot1_len    =   UFS_UBOOT_SIZE_KBYTES * 1024;
        ufs_boot0_backup_start = UFS_TOC0_BACKUP_SECTOR_START *  SECTOR_SIZE;
    }
    ufs_boot1_start_pre  =   UFS_UBOOT_SECTOR_START_PRE * SECTOR_SIZE ;
    ufs_boot1_len_pre    =   UFS_UBOOT_SIZE_KBYTES * 1024;
    inited =1;
    return;
}

static int writeUfsBoot(int fd, void *buf, off_t offset, size_t bootsize) {
    if (lseek(fd, 0, SEEK_SET) == -1) {
        LOG(ERROR) << "burnboot: reset the cursor failed! the error num is " << errno << ":" << strerror(errno);
        printf("burnboot: reset the cursor failed! the error num is %d:%s\n", errno, strerror(errno));
        return -1;
    }
    if (lseek(fd, offset, SEEK_CUR) == -1) {
        LOG(ERROR) << "burnboot: lseek failed! the error num is <<" << errno << ":" << strerror(errno);
        printf("burnboot: lseek failed! the error num is %d:%s\n", errno, strerror(errno));
        return -1;
    }
    LOG(INFO) << "burnboot: Write sd boot : offset =" << offset << "len=" << bootsize;
    printf("burnboot: Write sd boot : offset = 0x%lx, len= 0x%zx\n", offset, bootsize);
    int result = write(fd, buf, bootsize);
    fsync(fd);
    return result;
}

int burnUfsBoot0(BufferExtractCookie *cookie) {
    ufsBootInit();
    if (checkBoot0Sum(cookie)){
        LOG(ERROR) << "burnboot: illegal binary file!";
        printf("burnboot: illegal binary file!\n");
        return -1;
    }

    int fd = open(DEVNODE_PATH_UFS, O_RDWR);
    if (fd == -1) {
        LOG(ERROR) << "burnboot: open device node failed ! errno is: " << errno << ", " << strerror(errno);
        printf("burnboot: open device node failed ! errno is %d : %s\n", errno, strerror(errno));
        return -1;
    }

    int ret;
    // update boot0 backup
    LOG(INFO) << "burnUfsBoot0 in sda:offset =" << ufs_boot0_backup_start << "lne =" << cookie->len;
    printf("burnUfsBoot0 in sda:offset = 0x%x, len =0x%lx\n", ufs_boot0_backup_start, cookie->len);
    ret = writeUfsBoot(fd, cookie->buffer, ufs_boot0_backup_start, cookie->len);
    fsync(fd);

    if (ret > 0) {
        LOG(INFO) << "burnUfsBoot0 backup update success, writed " << ret << "bytes";
        printf("burnUfsBoot0 backup update success, writed %d bytes\n", ret);
    } else {
        LOG(INFO) << "burnUfsBoot0 backup update failed: " << ret;
        printf("burnUfsBoot0 backup update failed: %d \n", ret);
        return ret;
    }

    // update boot0
    LOG(INFO) << "burnUfsBoot0 in sda:offset = " << ufs_boot0_start << "len =" << cookie->len;
    printf("burnUfsBoot0 in sda:offset = 0x%x, len =0x%lx\n", ufs_boot0_start, cookie->len);
    ret = writeUfsBoot(fd, cookie->buffer, ufs_boot0_start, cookie->len);
    fsync(fd);
    close(fd);
    if (ret > 0) {
        LOG(INFO) << "burnboot: burnUfsBoot0 succeed! writed" << ret << " bytes";
        printf("burnboot: burnUfsBoot0 succeed! writed %d bytes\n", ret);
    }

    return ret;
}

int burnUfsUboot(BufferExtractCookie *cookie) {
    ufsBootInit();
    char *empty_buffer;
    int ret = -1;
    int defaultOffset = -1;

    if (checkUbootSum(cookie) && checkBoot1Sum(cookie)) {
        LOG(ERROR) << "burnboot: illegal uboot binary file!";
        printf("burnboot: illegal uboot binary file!\n");
        return -1;
    }

    LOG(INFO) << "burnboot: uboot binary length is " << cookie->len;
    printf("burnboot: uboot binary length is %ld\n", cookie->len);
    int fd = open(DEVNODE_PATH_UFS, O_RDWR);
    if (fd == -1) {
        LOG(ERROR) << "burnboot: open device node failed ! errno is " << errno << ":" << strerror(errno);
        printf("burnboot: open device node failed ! errno is %d : %s\n", errno, strerror(errno));
        return -1;
    }

    if (check_soc_is_secure()) {
        // update uboot backup
        ret = writeUfsBoot(fd, cookie->buffer, ufs_boot1_backup_start, cookie->len);
        if (ret > 0) {
            LOG(INFO) << "burnSdBoot1 backup succeed! writed " << ret << " bytes";
            printf("burnSdBoot1 backup succeed! writed %d bytes\n", ret);
        } else {
            LOG(INFO) << "burnSdBoot1 backup failed: " << ret;
            printf("burnSdBoot1 backup failed: %d \n", ret);
        }
        fsync(fd);

        // update uboot
        ret = writeUfsBoot(fd, cookie->buffer, ufs_boot1_start, cookie->len);
    } else {
        empty_buffer = (char *)malloc(ufs_boot1_len_pre);
        memset(empty_buffer, 0, ufs_boot1_len_pre);
        writeUfsBoot(fd, empty_buffer, ufs_boot1_start_pre, ufs_boot1_len_pre);
        free(empty_buffer);
        defaultOffset = getUbootstartsector(cookie) * SECTOR_SIZE;
        if (defaultOffset <= 0) defaultOffset = ufs_boot1_start;
        ret = writeUfsBoot(fd, cookie->buffer, defaultOffset, cookie->len);
    }

    fsync(fd);
    close(fd);

    if (ret > 0) {
        LOG(INFO) << "burnboot: burnSdUboot succeed! writed " << ret << " bytes";
        printf("burnboot: burnSdUboot succeed! writed %d bytes\n", ret);
    }
    return ret;
}
