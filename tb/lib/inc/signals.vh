`ifndef __SIGNALS_H_
`define __SIGNALS_H_

/*******************************************************************************/
/*-------------------------------- Definitions --------------------------------*/
/*******************************************************************************/
        `define FALSE                   0
        `define TRUE                    1

    /*================ Clock State =================*/
        `define PEAK_DETECT_LOCAL               0
        `define PEAK_DETECT_ZERO_CROSS_EXTREMUM 1
        `define PEAK_DETECT_ZERO_CROSS_MIDDLE   2

    /*================ Clock State =================*/
        `define CLK_STATE_LOW       0
        `define CLK_STATE_HIGH      1
        `define CLK_STATE_RISE      2
        `define CLK_STATE_FALL      3
        `define CLK_STATE_UNDIFINED 4

    /*=========== Value Representation ============*/
        `define DATA_REPRESENT_UNSIGNED   0
        `define DATA_REPRESENT_SIGN_MAG   1
        `define DATA_REPRESENT_ONEs_COMPL 2
        `define DATA_REPRESENT_TWOs_COMPL 3
        `define DATA_REPRESENT_OFFSET_BIN 4
        `define DATA_REPRESENT_BASE_n_2   5

`endif /* __SIGNALS_H_ */