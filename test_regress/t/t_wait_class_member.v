// DESCRIPTION: Verilator: Wait conditions reading class members
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d (%s !== %s)\n", `__FILE__,`__LINE__, (gotv), (expv), `"gotv`", `"expv`"); `stop; end while(0);
// verilog_format: on

class Value;
  int value;
  int other;
  int calls;

  function int read_value();
    calls++;
    return value;
  endfunction
endclass

class Node;
  Value val;
endclass

class Holder;
  Node node;
  int settled;

  task wait_value();
    wait (node.val.value == 1);
    settled = settled + 1;
  endtask
endclass

module t;
  Holder h;
  bit module_settled;
  bit method_settled;
  bit call_settled;
  int prev_calls;
  always #1ns;

  initial begin
    h = new;
    h.node = new;
    h.node.val = new;
    fork
      h.wait_value();
      begin
        wait (h.node.val.value == 2);
        module_settled = 1;
      end
      begin
        wait (h.node.val.value == 3);
        method_settled = 1;
      end
      begin
        wait (h.node.val.read_value() == 4);
        call_settled = 1;
      end
    join_none
    #2;
    `checkd(h.settled, 0)
    `checkd(module_settled, 0)
    `checkd(h.node.val.calls <= 2, 1)
    h.node.val.other = 1;
    #2;
    `checkd(h.settled, 0)
    `checkd(h.node.val.calls <= 3, 1)
    h.node.val.value = 1;
    #1;
    `checkd(h.settled, 1)
    `checkd(module_settled, 0)
    h.node.val.value = 2;
    #1;
    `checkd(module_settled, 1)
    h.node.val.value = 3;
    #1;
    `checkd(method_settled, 1)
    prev_calls = h.node.val.calls;
    #10;
    `checkd(h.node.val.calls, prev_calls)
    `checkd(call_settled, 0)
    h.node.val.value = 4;
    #1;
    `checkd(call_settled, 1)
    $write("*-* All Finished *-*\n");
    $finish;
  end
  initial begin
    #150;
    `stop;
  end
endmodule
