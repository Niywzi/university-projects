open_system('gm_FIRoldVersion');
cs.HiliteType = 'user2';
cs.ForegroundColor = 'black';
cs.BackgroundColor = 'lightblue';
set_param(0, 'HiliteAncestorsData', cs);
hilite_system('gm_FIRoldVersion/Programmable FIR via Registers/Discrete FIR Filter', 'user2');
annotate_port('gm_FIRoldVersion/Programmable FIR via Registers/Discrete FIR Filter', 0, 1, 'cp : 64.359 ns');
