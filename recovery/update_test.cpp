#include <stdio.h>
#include "UpdateCustom.h"

int main(int argc, char** argv)
{
    uint32_t slot = argv[1][0] - 48;
    printf("slot = %d\n", slot);
    UpdateExec("/data/ota_package/custom.zip", slot);
    return 0;
}