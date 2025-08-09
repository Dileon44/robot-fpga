////////////////////////////////////////////////////////////////////////////////
// -*- coding: utf-8; -*-
// -----------------------------------------------------------------------------
// [PURPOSE]  : Модуль SPI для проведения тестов.
// [FUNCTIONS]:
//
////////////////////////////////////////////////////////////////////////////////

`timescale 1ps / 1ps


/******************************************************************************/
/*-------------------------------- Inclusions --------------------------------*/
/******************************************************************************/
    // `include "spi.vh"
    // `include "signals.vh"

/******************************************************************************/
/*---------------------------- Module Description ----------------------------*/
/******************************************************************************/
module SPI_Master_TB
    #(
        parameter TIME_UPDATE_PERIOD_ps = 1000,
        parameter BITS_PER_FRAME        = 8,
        parameter BITS_BUFFER_SIZE      = BITS_PER_FRAME,
        parameter IDLE_LEVEL_SCLK       = 1,
        parameter IDLE_LEVEL_SDO        = 1,
        parameter FIRST_BIT             = `SPI_FIRST_BIT_MSB,
        parameter FIRST_WRITE_ON_nCS    = `FALSE,
        parameter LAST_CLK_IDLE         = `FALSE,
        parameter nCS_SET_DELAY_ps        = 0,

        parameter CLK_STATE_READ        = `CLK_STATE_FALL,
        parameter CLK_STATE_WRITE       = `CLK_STATE_FALL
    )
    (
        // Physical interface ports
            input       SDI_i,

            output reg  nCS_o,
            output reg  SCLK_o,
            output reg  SDO_o,

        // Data ports
            input       [(BITS_BUFFER_SIZE - 1):0]  Data_wr_i,

            output reg  [(BITS_BUFFER_SIZE - 1):0]  Data_rd_o,
            
        // Control ports
            input   nReset_i,
            input   Start_i,

        // Parameter ports
            input[63:0]     SCLK_freq_hz_i,
            input[31:0]     nCS_time_high_ps_i,

        // Informational ports
            output reg  Busy_o,
            output reg  Data_ready_o,
            output reg  Error_o
    );


/******************************************************************************/
/*----------------------------- Local Parameters -----------------------------*/
/******************************************************************************/
    localparam MSB_BUF_NUMBER       = BITS_BUFFER_SIZE - 1;
    localparam CLK_PRE_WRITE_LEVEL  = (CLK_STATE_WRITE == `CLK_STATE_FALL) ? 0 : 1;
    localparam CLK_PRE_READ_LEVEL   = (CLK_STATE_READ  == `CLK_STATE_FALL) ? 0 : 1;


/******************************************************************************/
/*-------------------------- Signals and  Variables --------------------------*/
/******************************************************************************/
    /*=============== Data Buffers ================*/
        reg[MSB_BUF_NUMBER:0]   data_wr_reg     = 0;
        reg[MSB_BUF_NUMBER:0]   data_rd_reg     = 0;

    /*================= Counters ==================*/
        integer     data_wr_cnt = 0;
        integer     data_rd_cnt = 0;

    /*================== States ===================*/
        reg [3:0]   sm_state;

    /*================= For Loop ==================*/
        integer     i = 0;
        
    /*================= For Loop ==================*/
        wire[63:0]  time_sclk_half_period_ps;
        wire[63:0]  time_sclk_half_period_upd_ps;
        wire[63:0]  time_sclk_period_ps;
        wire[63:0]  time_sclk_period_upd_ps;

    /*==================== Time ====================*/
        time        time_ncs_high_ps    = 0;
        time        time_write_delay_ps = 0;

/*******************************************************************************/
/*--------------------------------- Instances ---------------------------------*/
/*******************************************************************************/


/******************************************************************************/
/*--------------------------------- Behavior ---------------------------------*/
/******************************************************************************/
    /*================== Assignes ==================*/
        assign time_sclk_period_ps          = 1.0 / SCLK_freq_hz_i * 1e12;
        assign time_sclk_period_upd_ps      = time_sclk_period_ps - TIME_UPDATE_PERIOD_ps;
        assign time_sclk_half_period_ps     = time_sclk_period_ps / 2;
        assign time_sclk_half_period_upd_ps = time_sclk_half_period_ps - TIME_UPDATE_PERIOD_ps;

    /*==================== Main ====================*/
        always #TIME_UPDATE_PERIOD_ps begin
            if (!nReset_i) begin
                SCLK_o              <= IDLE_LEVEL_SCLK;
                SDO_o               <= IDLE_LEVEL_SDO;
                nCS_o               <= 1;
                Busy_o              <= 0;
                Data_ready_o        <= 0;
                Error_o             <= 0;

                data_wr_cnt         <= 0;
                data_rd_cnt         <= 0;

                time_ncs_high_ps    <= $time;

                sm_state            <= `SPI_STATE_IDLE;

            end else begin
                case (sm_state)
                
                    `SPI_STATE_IDLE: begin
                        Data_ready_o    <= 0;

                        data_rd_cnt     <= 0;

                        if (Start_i && (($time - time_ncs_high_ps) > nCS_time_high_ps_i)) begin
                            Busy_o      <= 1;

                            if (($time - time_write_delay_ps) >= nCS_SET_DELAY_ps) begin
                                nCS_o       <= 0;

                                sm_state    <= `SPI_STATE_TRANSMIT;
                                
                                if (FIRST_BIT == `SPI_FIRST_BIT_MSB)
                                    for (i = 0; i < BITS_PER_FRAME ; i = i + 1)
                                        data_wr_reg[i] = Data_wr_i[BITS_PER_FRAME - 1 - i];
                                else
                                    data_wr_reg = Data_wr_i;
                                
                                if (FIRST_WRITE_ON_nCS) begin
                                    SDO_o           <= data_wr_reg[data_wr_cnt];
                                    data_wr_cnt     <= 1;
                                    #(time_sclk_half_period_upd_ps);
                                end else begin
                                    data_wr_cnt <= 0;
                                    #(time_sclk_half_period_upd_ps);
                                end
                            end
                        end else begin
                            SCLK_o      <= IDLE_LEVEL_SCLK;
                            SDO_o       <= IDLE_LEVEL_SDO;
                            nCS_o       <= 1;
                            Busy_o      <= 0;

                            data_wr_cnt         <= 0;
                            time_write_delay_ps <= $time;
                        end
                    end

                    `SPI_STATE_TRANSMIT: begin
                        Busy_o  <= 1;

                        if ((SCLK_o == CLK_PRE_WRITE_LEVEL) && (data_wr_cnt < BITS_PER_FRAME)) begin
                            data_wr_cnt <= data_wr_cnt + 1;
                            SDO_o       <= data_wr_reg[data_wr_cnt];
                        end

                        if ((SCLK_o == CLK_PRE_READ_LEVEL) && (data_rd_cnt < BITS_PER_FRAME)) begin
                            data_rd_cnt                 <= data_rd_cnt + 1;
                            data_rd_reg[data_rd_cnt]    <= SDI_i;
                        end

                        if ((data_wr_cnt >= BITS_BUFFER_SIZE) && (data_rd_cnt >= BITS_BUFFER_SIZE)) begin
                            sm_state    <= `SPI_STATE_SET_RESULT;
                            if (LAST_CLK_IDLE) begin
                                SCLK_o  <= ~SCLK_o;
                                #(time_sclk_half_period_upd_ps);
                            end
                        end else begin
                            SCLK_o      <= ~SCLK_o;
                            #(time_sclk_half_period_upd_ps);
                        end
                    end

                    `SPI_STATE_SET_RESULT: begin
                        nCS_o               <= 1;
                        time_ncs_high_ps    <= $time;

                        if (FIRST_BIT == `SPI_FIRST_BIT_MSB) begin
                            for (i = 0; i < data_rd_cnt ; i = i + 1)
                                Data_rd_o[i] <= data_rd_reg[data_rd_cnt - 1 - i];
                        end else
                            Data_rd_o   <= data_rd_reg;
                        
                        sm_state   <= `SPI_STATE_FINISH;
                    end

                    `SPI_STATE_FINISH: begin
                        Data_ready_o        <= 1;
                        Busy_o              <= 0;

                        sm_state            <= `SPI_STATE_IDLE;
                    end

                    `SPI_STATE_ABORT: begin
                        Error_o     <= 1;
                        sm_state    <= `SPI_STATE_FINISH;
                    end

                    default: begin
                        Error_o     <= 1;
                        sm_state = `SPI_STATE_IDLE;
                    end
                endcase

            end
        end
endmodule