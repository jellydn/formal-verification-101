// Probe: copy of atomic-update with an invariant that MUST fail.
// It proves the checker reaches the state where both workers finish,
// so the pass of atomic-update is not vacuous.
let version = 0;
let writes = 0;
let doneA = false;
let doneB = false;

export const updateA = () => {
	if (doneA) return;
	version += 1;
	writes += 1;
	doneA = true;
};
export const updateB = () => {
	if (doneB) return;
	version += 1;
	writes += 1;
	doneB = true;
};

export const neverBothDone = () => !(doneA && doneB);
