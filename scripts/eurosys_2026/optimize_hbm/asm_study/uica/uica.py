#!/usr/bin/env python3
"""Run tools/uiCA (cpu_simulator) with one fix applied at load time, without touching the submodule:
uops.info's instructions.xml names VEX GPR iforms 'ANDN_GPR32d_GPR32d_GPR32d', the XED that uiCA bundles
decodes them as 'ANDN_VGPR32d_VGPR32d_VGPR32d', so every andn (and other BMI1/2 forms) was reported
"X - Instruction not supported" and simulated as nothing. Aliases are added for the VGPR names.

Second fix (source patch applied in memory): the fork's rename-time execution path for 0-uop instructions
(Golden Cove: add/lea reg,imm at rename) aliases outputs to the source's renamed operand without updating
multiUseGPRDict, so the later bookkeeping `multiUseGPRDict[prevRenOp].remove(key)` raises KeyError on some
blocks (seen on clang/gcc15 hot paths). The patch skips the remove when the key is not in the list; it only
affects the move-elimination slot accounting of that one aliased register.

    uica.py <file.o> [uiCA options...]          (default -arch EMR)
"""
import importlib, runpy, sys
from pathlib import Path
UICA = Path("/opt/DRAMHiT/tools/uiCA")
sys.path.insert(0, str(UICA))
args = sys.argv[1:]
arch = args[args.index("-arch") + 1] if "-arch" in args else "EMR"
if "-arch" not in args:
    args += ["-arch", arch]
m = importlib.import_module(f"instrData.{arch}_data")
added = 0
for k in list(m.instrData):
    if "GPR32d" in k or "GPR64q" in k:
        alias = k.replace("_GPR32d", "_VGPR32d").replace("_GPR64q", "_VGPR64q")
        if alias != k and alias not in m.instrData:
            m.instrData[alias] = m.instrData[k]; added += 1
# UICA_OVERRIDE='{"RBWidth": 256, ...}': override microarchitecture parameters (e.g. an SMT per-thread approximation)
import json, os
if os.environ.get("UICA_OVERRIDE"):
    import microArchConfigs
    for k, v in json.loads(os.environ["UICA_OVERRIDE"]).items():
        setattr(microArchConfigs.MicroArchConfigs[arch], k, v)
sys.argv = [str(UICA / "uiCA.py")] + args
src = (UICA / "uiCA.py").read_text()
old = "self.multiUseGPRDict[prevRenOp].remove(key)"
# fixed in cpu_simulator by using .discard(key); patch only an older checkout that still has .remove(key)
if src.count(old) == 1:
    src = src.replace(old, "(key in self.multiUseGPRDict[prevRenOp]) and self.multiUseGPRDict[prevRenOp].remove(key)")
g = {"__name__": "__main__", "__file__": str(UICA / "uiCA.py")}
exec(compile(src, str(UICA / "uiCA.py"), "exec"), g)
