import Foundation
import Domain

// Dragging over the keyboard: a rectangle from an empty place chooses the controls it touches; a control dragged onto
// another trades actions with it, and controls chosen together move together, those they cover filling the places
// they left. Points are in the drawing's space (`KeyboardDrawing`), as the keyboard is drawn — turned.
extension KeyboardEditorViewModel {
    /// How many controls are chosen together — nought or one when there is no group.
    public var groupCount: Int { group.count }

    public func dragBegan(at point: LayoutPoint) {
        guard isReady, let geometry = drawnGeometry else { return }
        if let control = Self.control(at: point, in: geometry, layout: resolvedLayout?.layout) {
            let controls = group.contains(control) && group.count > 1 ? group : [control]
            if controls.count == 1 {
                selection = control
                group = []
            }
            drag = .moving(controls: controls, anchor: control, start: point, current: point, moves: nil)
        } else {
            group = []
            drag = .marquee(start: point, current: point)
        }
    }

    public func dragMoved(to point: LayoutPoint) {
        guard let geometry = drawnGeometry, let layout = resolvedLayout?.layout else { return }
        switch drag {
        case .marquee(let start, _)?:
            drag = .marquee(start: start, current: point)
            let area = Self.rect(start, point)
            group = Set(layout.controls.filter { control in
                geometry.rects[control].map { Self.intersects($0, area) } ?? false
            })
        case .moving(let controls, let anchor, let start, _, _)?:
            let moves = Self.control(at: point, in: geometry, layout: layout).flatMap { target in
                target == anchor ? nil : Self.moves(controls, anchor: anchor, onto: target, in: geometry, layout: layout)
            }
            drag = .moving(controls: controls, anchor: anchor, start: start, current: point, moves: moves)
        case nil:
            break
        }
    }

    public func dragEnded(at point: LayoutPoint) {
        dragMoved(to: point)
        defer { drag = nil }
        switch drag {
        case .marquee?:
            // One control chosen is the selection; several are a group, and none is selected.
            if group.count == 1 {
                selection = group.first
                group = []
            } else if group.count > 1 {
                selection = nil
            }
        case .moving(let controls, let anchor, _, _, let moves)?:
            guard let geometry = drawnGeometry, let layout = resolvedLayout?.layout,
                  let target = Self.control(at: point, in: geometry, layout: layout), target != anchor
            else { return }
            guard let moves, isReady, let capabilities else {
                show(.cannotMoveThere)
                return
            }
            let outcome = rearrange.execute(moves, in: &configuration, layer: layer, capabilities: capabilities)
            report(outcome)
            guard outcome == .applied else { return }
            // The selection follows what was moved.
            let landed = Set(moves.filter { controls.contains($0.value) }.keys)
            if controls.count == 1 {
                selection = landed.first
            } else {
                group = landed
            }
        case nil:
            break
        }
    }

    public func dragCancelled() {
        if case .marquee? = drag { group = [] }
        drag = nil
    }

    /// Chooses no controls together.
    public func clearGroup() {
        group = []
    }

    // MARK: - Where controls land

    /// The control drawn at `point`, a little beyond its edge included.
    static func control(at point: LayoutPoint, in geometry: LayoutGeometry, layout: KeyboardLayout?) -> ControlID? {
        let controls = layout?.controls ?? Array(geometry.rects.keys)
        let hits = controls.compactMap { control -> (ControlID, Double)? in
            guard let rect = geometry.rects[control] else { return nil }
            let slack = min(rect.width, rect.height) * 0.1
            guard point.x >= rect.x - slack, point.x <= rect.maxX + slack, point.y >= rect.y - slack,
                  point.y <= rect.maxY + slack
            else { return nil }
            return (control, hypot(point.x - rect.midX, point.y - rect.midY))
        }
        return hits.min { $0.1 < $1.1 }?.0
    }

    /// What dropping `controls`, dragged by `anchor`, onto `target` does: each control moves by the distance from
    /// the anchor to the target, onto the control drawn there; the controls they cover take the places they left, in
    /// the order the keyboard reads. Nil when one of them lands on nothing.
    static func moves(
        _ controls: Set<ControlID>, anchor: ControlID, onto target: ControlID, in geometry: LayoutGeometry,
        layout: KeyboardLayout
    ) -> [ControlID: ControlID]? {
        guard let from = geometry.rects[anchor], let to = geometry.rects[target] else { return nil }
        let dx = to.midX - from.midX, dy = to.midY - from.midY
        var landing: [ControlID: ControlID] = [:]
        for control in controls {
            guard let rect = geometry.rects[control],
                  let spot = Self.control(at: LayoutPoint(x: rect.midX + dx, y: rect.midY + dy), in: geometry, layout: layout)
            else { return nil }
            landing[control] = spot
        }
        let landed = Set(landing.values)
        guard landed.count == controls.count else { return nil }
        let order = { (control: ControlID) -> (Double, Double) in
            let rect = geometry.rects[control]
            return ((rect?.midY ?? 0).rounded(), (rect?.midX ?? 0).rounded())
        }
        let left = controls.subtracting(landed).sorted { order($0) < order($1) }
        let covered = landed.subtracting(controls).sorted { order($0) < order($1) }
        var moves: [ControlID: ControlID] = [:]
        for (control, spot) in landing { moves[spot] = control }
        for (place, control) in zip(left, covered) { moves[place] = control }
        return moves
    }

    static func intersects(_ a: LayoutRect, _ b: LayoutRect) -> Bool {
        a.x <= b.maxX && b.x <= a.maxX && a.y <= b.maxY && b.y <= a.maxY
    }
}
