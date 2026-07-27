`timescale 1ns / 1ps

module ImgROM_Reader (
    input  logic                       de,
    input  logic [                9:0] x_pixel,
    input  logic [                9:0] y_pixel,
    output logic [$clog2(320*240)-1:0] addr,
    input  logic [               15:0] imgPxlData,
    output logic [                3:0] port_red,
    output logic [                3:0] port_green,
    output logic [                3:0] port_blue
);
    logic displaArea;

    assign displaArea = (x_pixel < 320) && (y_pixel < 240);

    // assign addr = de ? (320 * y_pixel + x_pixel) : 'd0;
    assign addr = displaArea ? (320 * y_pixel + x_pixel) : 'd0;

    assign {port_red, port_green, port_blue} = displaArea ? {imgPxlData[15:12], imgPxlData[10:7], imgPxlData[4:1]} : 'd0;
endmodule
