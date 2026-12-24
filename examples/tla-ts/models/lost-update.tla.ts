// Two workers read a shared version, then write version + 1.
// The read and the write are separate steps (check-then-act).
type Pc = "start" | "read" | "done";

let pcA: Pc = "start";
let pcB: Pc = "start";
let seenA = 0;
let seenB = 0;
let version = 0;
let writes = 0;

export const readA = () => {
	if (pcA !== "start") return;
	seenA = version;
	pcA = "read";
};
export const readB = () => {
	if (pcB !== "start") return;
	seenB = version;
	pcB = "read";
};
export const writeA = () => {
	if (pcA !== "read") return;
	version = seenA + 1;
	writes += 1;
	pcA = "done";
};
export const writeB = () => {
	if (pcB !== "read") return;
	version = seenB + 1;
	writes += 1;
	pcB = "done";
};

// Every write must show in the version. A lost update breaks this.
export const noLostUpdate = () => version === writes;
