// DESCRIPTION: Verilator: Wait conditions only wake for writes to watched class objects
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
// verilog_format: on

class Value;
  int value;
  int reads;

  function int read_value();
    reads++;
    return value;
  endfunction
endclass

class Holder;
  Value relevant;
  Value unrelated;
endclass

module t;
  Holder h;
  bit settled;
  int calls_before;
  always #1ns;

  initial begin
    h = new;
    h.relevant = new;
    h.unrelated = new;

    fork
      begin
        wait (h.relevant.read_value() == 1);
        settled = 1;
      end
    join_none

    #3;
    if (settled) begin
      $write("%%Error: wait settled before relevant write\n");
      `stop;
    end
    calls_before = h.relevant.reads;
    repeat (8) begin
      #1;
      h.unrelated.value = h.unrelated.value + 1;
    end
    #1;
    if (h.relevant.reads != calls_before) begin
      $write("%%Error: unrelated object write woke wait: reads=%0d expected=%0d\n",
             h.relevant.reads, calls_before);
      `stop;
    end
    if (settled) begin
      $write("%%Error: wait settled after unrelated write\n");
      `stop;
    end
    h.relevant.value = 1;
    #1;
    if (!settled) begin
      $write("%%Error: wait did not settle after relevant write\n");
      `stop;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
  initial begin
    #100;
    `stop;
  end
endmodule
