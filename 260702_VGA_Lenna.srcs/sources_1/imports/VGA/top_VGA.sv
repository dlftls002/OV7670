`timescale 1ns / 1ps

module top_VGA (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] sw_red,
    input  logic [3:0] sw_green,
    input  logic [3:0] sw_blue,
    input  logic [1:0] sw_mode,
    output logic       h_sync,
    output logic       v_sync,
    output logic [3:0] port_red,
    output logic [3:0] port_green,
    output logic [3:0] port_blue
);

    logic [9:0] x_pixel, y_pixel;
    logic [9:0] f_x_pixel, f_y_pixel;
    logic       de;
    logic [11:0] w_sw_color, w_color_bar, w_rom;
    logic [$clog2(320*240)-1:0] addr;
    logic [15:0] imgPxlData;

    assign f_x_pixel = (sw_mode == 2'b11) ? x_pixel[9:1] : x_pixel;
    assign f_y_pixel = (sw_mode == 2'b11) ? y_pixel[9:1] : y_pixel;

    VGA_RGB_SW U_VGA_RGB_SW (
        .*,
        .port_red  (w_sw_color[11:8]),
        .port_green(w_sw_color[7:4]),
        .port_blue (w_sw_color[3:0])
    );

    VGA_Decoder U_VGA_Decoder (.*);

    ImgROM U_ImgROM (
        .*,
        .data(imgPxlData)
    );

    ImgROM_Reader U_ImgROM_Reader (
        .*,
        .x_pixel   (f_x_pixel),
        .y_pixel   (f_y_pixel),
        .port_red  (w_rom[11:8]),
        .port_green(w_rom[7:4]),
        .port_blue (w_rom[3:0])
    );

    ColorBar U_ColorBar (
        .*,
        .port_red  (w_color_bar[11:8]),
        .port_green(w_color_bar[7:4]),
        .port_blue (w_color_bar[3:0])
    );

    mux_4x1 U_MUX_Switch_ColorBar (
        .sel(sw_mode),
        .x0 (w_sw_color),
        .x1 (w_color_bar),
        .x2 (w_rom),
        .x3 (w_rom),
        .y  ({port_red, port_green, port_blue})
    );

endmodule

module mux_4x1 (
    input  logic [ 1:0] sel,
    input  logic [11:0] x0,
    input  logic [11:0] x1,
    input  logic [11:0] x2,
    input  logic [11:0] x3,
    output logic [11:0] y
);
    always_comb begin
        case (sel)
            2'b00:   y = x0;
            2'b01:   y = x1;
            2'b10:   y = x2;
            2'b11:   y = x3;
            default: y = 12'd0;
        endcase
    end
endmodule
