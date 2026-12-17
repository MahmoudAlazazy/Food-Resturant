/* The paint hook: the router owns the render cycle, screens ask for another one. */
let painter = null;

export function setPainter(fn) {
  painter = fn;
}

export function repaint(options) {
  if (!painter) throw new Error('No painter registered: the router must call setPainter before any screen repaints.');
  return painter(options);
}

/* Repaint without reloading: for an edit that is not saved yet. */
export const repaintLocal = () => repaint({ reload: false });
