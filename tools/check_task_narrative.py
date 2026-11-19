#!/usr/bin/env python3
from task_narrative import selected_inputs, verify

if __name__ == '__main__':
    try:
        with selected_inputs():
            count = verify()
        print(f'task-narrative: PASS exact source reconstruction and retained contracts for {count} predecessor IDs')
    except (ValueError, OSError) as error:
        raise SystemExit('task-narrative: FAIL ' + str(error))
