///|
#module("fixture")
extern "js" fn connect(
  mount : (Bool, Bool) -> Unit,
  locale : (String) -> Unit,
  sample : (Int32, Int32, Bool) -> Unit,
  select : (Int32) -> Int32,
  complete : (Int32, Int32) -> Unit,
) -> Unit = "connect"

///|
#module("fixture")
extern "js" fn write(field : String, value : String) -> Unit = "write"

///|
let language : @signals.Signal[@i18n.Locale] = @signals.signal(En)

///|
let rate : @signals.Signal[Int32?] = @signals.signal(None)

///|
let status : @signals.Signal[Bool?] = @signals.signal(None)

///|
let stops : Array[() -> Unit] = []

///|
let revision : Ref[Int32] = Ref(0)

///|
let active : Ref[Bool] = Ref(false)

///|
let selected : Ref[Bool] = Ref(true)

///|
fn labels(locale : @i18n.Locale) -> Unit {
  write("lang", locale.lang())
  write("dir", locale.dir())
  write("stack", locale.text(StackPanels))
  write("palette", locale.text(Palette))
  write("controls", locale.text(Controls))
  write("available", locale.text(Available))
  write("disabled", locale.text(Disabled))
  write("heading", locale.text(Overview))
  write("regular", locale.text(Comfortable))
  write("dense", locale.text(Compact))
  write("speed", locale.text(Speed))
  write("host", locale.text(Host))
  write("button", locale.text(Refresh))
}

///|
fn repaint() -> Unit {
  let locale = language.get()
  write(
    "rate",
    match rate.get() {
      Some(n) => locale.number(n) + " Mbps"
      None => "—"
    },
  )
  write(
    "status",
    locale.text(if status.get() == Some(true) { Online } else { Missing }),
  )
}

///|
let resources : @browser.Scope = @browser.Scope::new()

///|
#module("fixture")
extern "js" fn refresh() -> Unit = "refresh"

///|
fn mount(on : Bool, incremental : Bool) -> Unit {
  active.val = false
  resources.clear()
  pending.cancel()
  pin.val = None
  current.val = None
  for stop in stops {
    stop()
  }
  stops.clear()
  rate.set(None)
  status.set(None)
  revision.val = -1
  selected.val = incremental
  guard on else { return }
  active.val = true
  for id in ["regular-3", "dense-3"] {
    resources.keep(@browser.by_id(id).listen("click", _ => refresh()))
  }
  labels(language.get())
  if incremental {
    stops.push(
      @reactive.observe(
        () => rate.get().map(n => (n, language.get())),
        pair => write("rate", pair.1.number(pair.0) + " Mbps"),
        gap=() => write("rate", "—"),
      ),
    )
    stops.push(
      @signals.watch_immediate(() => (status.get(), language.get()), (pair, _) => {
        write(
          "status",
          pair.1.text(if pair.0 == Some(true) { Online } else { Missing }),
        )
      }),
    )
  } else {
    repaint()
  }
}

///|
/// The adapter supplies a snapshot at zero, positive ordered changes and a gap at -1.
fn sample(seq : Int32, speed : Int32, online : Bool) -> Unit {
  guard active.val else { return }
  if seq < 0 || (seq != 0 && (revision.val < 0 || seq != revision.val + 1)) {
    revision.val = -1
    current.val = None
    if pin.val is None {
      rate.set(None)
    }
    status.set(None)
  } else {
    revision.val = seq
    current.val = if speed < 0 { None } else { Some(speed) }
    if pin.val is None {
      rate.set(current.val)
    }
    status.set(Some(online))
  }
  if !selected.val {
    repaint()
  }
}

///|
let pending : @reactive.Query = @reactive.Query::new()

///|
let pin : Ref[Int32?] = Ref(None)

///|
let current : Ref[Int32?] = Ref(None)

///|
#module("fixture")
extern "js" fn cancel() -> Unit = "cancel"

///|

///|
fn main {
  on_finish(() => @coverage.end())
  connect(
    (a, b) => mount(a, b),
    tag => {
      guard active.val else { return }
      let next = @i18n.locale(tag)
      language.set(next)
      labels(next)
      if !selected.val {
        repaint()
      }
    },
    (a, b, c) => sample(a, b, c),
    index => {
      guard active.val else { return -1 }
      if index < 0 {
        pending.cancel()
        pin.val = None
        rate.set(current.val)
        return -1
      }
      pin.val = Some(index)
      rate.set(None)
      pending.begin(() => cancel())
    },
    (ticket, speed) => if pending.finish(ticket) { rate.set(Some(speed)) },
  )
}

///|
/// Include callbacks that ran after startup.
#module("fixture")
extern "js" fn on_finish(flush : () -> Unit) -> Unit = "on_finish"
