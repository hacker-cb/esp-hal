/* Code linked to run from internal memory the second-stage bootloader does
   not load it into: the APP CPU's cache block (`app-cpu-cache-as-iram`), from
   which the bootloader itself runs, and RTC FAST memory
   (`use_rtc_fast_hot_ld_hook`), which it does not load after a deep sleep.
   Each is stored in flash after `.rodata` and copied in before `main`
   (`soc::xtensa::__init_hot_text`); an image's sections are moved to their
   load addresses before it is flashed. */
SECTIONS {
#IF ESP_HAL_CONFIG_APP_CPU_CACHE_AS_IRAM
  .appcache.text : ALIGN(4)
  {
    _appcache_text_start = ABSOLUTE(.);
    /* Each pattern one `*(...)` group, a function's literal pool next to
       its code, as in `text.x`. */
    INCLUDE "appcache_hook.x"
    . = ALIGN(4);
    _appcache_text_end = ABSOLUTE(.);
  } > app_cache_iram_seg AT > RODATA
  _appcache_text_load = LOADADDR(.appcache.text);
#ENDIF
#IF ESP_HAL_CONFIG_USE_RTC_FAST_HOT_LD_HOOK
  .rtc_fast.hot : ALIGN(4)
  {
    _rtc_fast_hot_start = ABSOLUTE(.);
    INCLUDE "rtc_fast_hot_hook.x"
    . = ALIGN(4);
    _rtc_fast_hot_end = ABSOLUTE(.);
    /* Up to `.rtc_fast.text`'s alignment, so that it starts where this
       ends and the data bus's dummy pads past both by their sizes
       (`fixups/rtc_fast_rwdata_dummy.x`). */
    . = ALIGN(ALIGNOF(.rtc_fast.text));
  } > RTC_FAST_RWTEXT AT > RODATA
  _rtc_fast_hot_load = LOADADDR(.rtc_fast.hot);
#ENDIF
}
