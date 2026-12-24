// Same two workers, but read and write happen in one atomic step
// (like a compare-and-set under a lock).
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

export const noLostUpdate = () => version === writes;
