from pathlib import Path
from itertools import product
from vunit import VUnit

import testdata

testdata.generate_ref(num=1000)

vu = VUnit.from_argv()
vu.add_osvvm()

tb_path = Path(__file__).parent

# add altera
vu.add_external_library('altera_mf', tb_path / 'altera')

# add design sources
design = vu.add_library("design")
design.add_source_files(tb_path / ".." / "src" / "*.vhd")
design.add_source_files(tb_path / ".." / "src" / "sqrt_table" / "*.vhd")
design.add_source_files(tb_path / ".." / "src" / "pll" / "*.vhd")


# add testbench source
testbenchlib = vu.add_library('testbench')
testbenchlib.add_source_files(tb_path / "*.vhd")

# tb_sqrt configs
tb_sqrt = testbenchlib.test_bench("tb_sqrt")
tb_sqrt.add_config(name=f"default")


vu.set_sim_option('ghdl.elab_flags', ['-fsynopsys'])


vu.main()
