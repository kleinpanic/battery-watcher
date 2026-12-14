/* Regression harness for check_thresholds() hysteresis: fuel-gauge noise
 * oscillating around a threshold during discharge must not re-fire the
 * notification, while a charging reset re-arms the threshold so the next
 * discharge cycle notifies again.
 *
 * src/main.c is compiled with -Dmain=bw_main by tests/test_hysteresis.sh so
 * this file can own main(). The shell harness counts notification lines.
 */
#include <stdio.h>
#include <stdlib.h>
#include "config.h"

void check_thresholds(int capacity, int is_discharging);
void reset_thresholds(void);

int main(void)
{
    /* Each notification prints exactly one line through /bin/echo. */
    setenv("BATTERY_NOTIFY_CMD", "/bin/echo", 1);

    /* Above every threshold: nothing fires and nothing is armed. */
    check_thresholds(30, 1);

    /* First crossing of the 25% threshold: exactly one notice. */
    check_thresholds(25, 1);

    /* Gauge noise rebounds one point above the threshold. That stays inside
     * the hysteresis band, so the threshold must not re-arm and the next
     * reading at the threshold must not notify again. */
    check_thresholds(26, 1);
    check_thresholds(25, 1);

    /* Plugged in: the charging-edge reset re-arms every threshold, so the
     * next discharge crossing notifies once more. */
    reset_thresholds();
    check_thresholds(25, 1);

    return 0;
}
