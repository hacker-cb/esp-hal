/*
 This fix up is required when the RTC fast memory is split across two address spaces.
 This fix up pads the _data bus_ address space by the size of the code accessed by the instruction bus.
*/

SECTIONS {
  .rtc_fast.dummy (NOLOAD) :
  {
    _rtc_dummy_start = ABSOLUTE(.); /* needed to make section proper size */
#IF ESP_HAL_CONFIG_USE_RTC_FAST_HOT_LD_HOOK
    /* `.rtc_fast.hot` first, padded to `.rtc_fast.text`'s alignment
       (`hot_text.x`), then `.rtc_fast.text` right after it: their sizes
       are the span of the code. */
    . = . + SIZEOF(.rtc_fast.hot) + SIZEOF(.rtc_fast.text);
#ELSE
    . = . + SIZEOF(.rtc_fast.text);
#ENDIF
    _rtc_dummy_end = ABSOLUTE(.); /* needed to make section proper size */
  } > RTC_FAST_RWDATA
}
INSERT BEFORE .rtc_fast.data;