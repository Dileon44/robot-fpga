`ifndef __SPI_H_
`define __SPI_H_

/*******************************************************************************/
/*-------------------------------- Definitions --------------------------------*/
/*******************************************************************************/
    `define SPI_UPDATE_PERIOD_ps        1000

    `define SPI_FIRST_BIT_LSB       0
    `define SPI_FIRST_BIT_MSB       1

    /*================= SPI State =================*/
        `define SPI_STATE_IDLE          0
        `define SPI_STATE_TRANSMIT      1
        `define SPI_STATE_SET_RESULT    2
        `define SPI_STATE_FINISH        3
        `define SPI_STATE_ABORT         4

`endif /*__SPI_H_*/