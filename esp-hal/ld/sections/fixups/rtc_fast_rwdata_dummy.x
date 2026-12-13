/*
 This fix up is required when the RTC fast memory is split across two address spaces.
 This fix up pads the _data bus_ address space by the size of the code accessed by the instruction bus.
*/

SECTIONS {
  .rtc_fast.dummy (NOLOAD) :
  {
    _rtc_dummy_start = ABSOLUTE(.); /* needed to make section proper size */
#IF ESP_HAL_CONFIG_USE_RTC_FAST_HOT_LD_HOOK
    /* `.rtc_fast.hot` first, then `.rtc_fast.text`: the span from the
       region's start to the end of the code, the alignment between the two
       included — a number, not an address in `.rtc_fast.text`. */
    . = . + ABSOLUTE(ADDR(.rtc_fast.text) + SIZEOF(.rtc_fast.text) - ORIGIN(RTC_FAST_RWTEXT));
#ELSE
    . = . + SIZEOF(.rtc_fast.text);
#ENDIF
    _rtc_dummy_end = ABSOLUTE(.); /* needed to make section proper size */
  } > RTC_FAST_RWDATA
}
INSERT BEFORE .rtc_fast.data;