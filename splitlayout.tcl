# splitlayout.tcl -- Multi-pane split layout megawidget (TclOO).
package require Tcl 9.0-
package require Tk 9.0-
package require argparse

# Private hand cursors: embedded artwork, platform loading, and shared temporary-file lifetime.
namespace eval ::splitlayout::cursors {
    variable Owners {}
    variable Cache {}
    variable Files {}
    variable Assets {}
    dict set Assets open xbm {#define hand_width 32
#define hand_height 32
#define hand_x_hot 15
#define hand_y_hot 16
static unsigned char hand_bits[] = {
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x07, 0x00,
    0x00, 0x80, 0x78, 0x00, 0x00, 0xf0, 0x88, 0x00, 0x00, 0x88, 0x88, 0x00,
    0x00, 0x88, 0x88, 0x03, 0x00, 0x88, 0x88, 0x04, 0x00, 0x88, 0x88, 0x04,
    0x80, 0x89, 0x88, 0x04, 0x40, 0x8a, 0x88, 0x04, 0x40, 0x8c, 0x88, 0x04,
    0x40, 0x0c, 0x80, 0x04, 0x80, 0x00, 0x00, 0x04, 0x80, 0x00, 0x00, 0x04,
    0x00, 0x01, 0x00, 0x04, 0x00, 0x01, 0x00, 0x04, 0x00, 0x02, 0x00, 0x02,
    0x00, 0x04, 0x00, 0x02, 0x00, 0x04, 0x00, 0x02, 0x00, 0x08, 0x00, 0x01,
    0x00, 0x08, 0x00, 0x01, 0x00, 0x10, 0x00, 0x01, 0x00, 0xf0, 0xff, 0x01,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00};
}
    dict set Assets open mask {#define mask_width 32
#define mask_height 32
#define mask_x_hot 15
#define mask_y_hot 16
static unsigned char mask_bits[] = {
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x07, 0x00,
    0x00, 0x80, 0x7f, 0x00, 0x00, 0xf0, 0xff, 0x00, 0x00, 0xf8, 0xff, 0x00,
    0x00, 0xf8, 0xff, 0x03, 0x00, 0xf8, 0xff, 0x07, 0x00, 0xf8, 0xff, 0x07,
    0x80, 0xf9, 0xff, 0x07, 0xc0, 0xfb, 0xff, 0x07, 0xc0, 0xfb, 0xff, 0x07,
    0xc0, 0xff, 0xff, 0x07, 0x80, 0xff, 0xff, 0x07, 0x80, 0xff, 0xff, 0x07,
    0x00, 0xff, 0xff, 0x07, 0x00, 0xff, 0xff, 0x07, 0x00, 0xfe, 0xff, 0x03,
    0x00, 0xfc, 0xff, 0x03, 0x00, 0xfc, 0xff, 0x03, 0x00, 0xf8, 0xff, 0x01,
    0x00, 0xf8, 0xff, 0x01, 0x00, 0xf0, 0xff, 0x01, 0x00, 0xf0, 0xff, 0x01,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00};
}
    dict set Assets open cur {
        AAACAAEAICACAA8AEAAwAQAAFgAAACgAAAAgAAAAQAAAAAEAAQAAAAAAAAEAAAAAAAAAAAAAAgAAAAIAAAAAAAAA////AAAAAAAA
        AAAAAAAAAAAAAAAAAAAAAAAAAAAH/wAAD/8AAA//AAAf/4AAH/+AAD//gAB//8AAf//AAP//wAD//8ABz/7AAc7uwAGO7sAADu7A
        AA7uwAAO7sAADu4AAA7uAAAA7gAAAOAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA////////////////////////////8AB///AA
        f//gAH//4AB//8AAP//AAD//gAA//wAAH/8AAB/+AAAf/gAAH/wAAB/8IAAf/CAAH/5gAB//4AAf/+AAH//gAD//4AD///AA///+
        Af///x////////////////////////////8=
    }
    dict set Assets closed xbm {#define hand_width 32
#define hand_height 32
#define hand_x_hot 15
#define hand_y_hot 16
static unsigned char hand_bits[] = {
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x07, 0x00, 0x00, 0xf0, 0x78, 0x00, 0x00, 0x88, 0x88, 0x00,
    0x00, 0x88, 0x88, 0x00, 0x00, 0x88, 0x88, 0x03, 0x00, 0x8f, 0x88, 0x04,
    0x80, 0x88, 0x88, 0x04, 0x80, 0x88, 0x88, 0x04, 0x80, 0x08, 0x80, 0x04,
    0x00, 0x09, 0x00, 0x04, 0x00, 0x01, 0x00, 0x04, 0x00, 0x02, 0x00, 0x04,
    0x00, 0x04, 0x00, 0x02, 0x00, 0x04, 0x00, 0x02, 0x00, 0x08, 0x00, 0x02,
    0x00, 0x08, 0x00, 0x02, 0x00, 0x10, 0x00, 0x01, 0x00, 0xf0, 0xff, 0x01,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00};
}
    dict set Assets closed mask {#define mask_width 32
#define mask_height 32
#define mask_x_hot 15
#define mask_y_hot 16
static unsigned char mask_bits[] = {
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x07, 0x00, 0x00, 0xf0, 0x7f, 0x00, 0x00, 0xf8, 0xff, 0x00,
    0x00, 0xf8, 0xff, 0x00, 0x00, 0xf8, 0xff, 0x03, 0x00, 0xff, 0xff, 0x07,
    0x80, 0xff, 0xff, 0x07, 0x80, 0xff, 0xff, 0x07, 0x80, 0xff, 0xff, 0x07,
    0x00, 0xff, 0xff, 0x07, 0x00, 0xff, 0xff, 0x07, 0x00, 0xfe, 0xff, 0x07,
    0x00, 0xfc, 0xff, 0x03, 0x00, 0xfc, 0xff, 0x03, 0x00, 0xf8, 0xff, 0x03,
    0x00, 0xf8, 0xff, 0x03, 0x00, 0xf0, 0xff, 0x01, 0x00, 0xf0, 0xff, 0x01,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00};
}
    dict set Assets closed cur {
        AAACAAEAICACAA8AEAAwAQAAFgAAACgAAAAgAAAAQAAAAAEAAQAAAAAAAAEAAAAAAAAAAAAAAgAAAAIAAAAAAAAA////AAAAAAAA
        AAAAAAAAAAAAAAAAAAAAAAAAAAAH/wAAD/+AAA//gAAf/4AAH/+AAD//wAB//8AAb//AAO/+wADu7sAA7u7AAA7uwAAO7gAADu4A
        AA7uAAAA4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA////////////////////////////8AB///AA
        f//gAD//4AA//8AAP//AAD//gAAf/wAAH/8AAB/+AAAf/gAAH/4AAB//AAAf/+AAP//gAP//4AD///AB////H///////////////
        //////////////////////////////////8=
    }
    dict set Assets drag xbm {#define hand_width 32
#define hand_height 32
#define hand_x_hot 15
#define hand_y_hot 16
static unsigned char hand_bits[] = {
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0xfc, 0x7f, 0x00, 0x00, 0x04, 0x50, 0x00, 0x00, 0x04, 0x40, 0x00, 0x00,
    0xfc, 0x7f, 0x00, 0x00, 0x04, 0x40, 0x00, 0x00, 0x04, 0x40, 0x00, 0x00,
    0x04, 0x40, 0x07, 0x00, 0x04, 0xf0, 0x78, 0x00, 0x04, 0x88, 0x88, 0x00,
    0x04, 0x88, 0x88, 0x00, 0x04, 0x88, 0x88, 0x03, 0xfc, 0x8f, 0x88, 0x04,
    0x80, 0x88, 0x88, 0x04, 0x80, 0x88, 0x88, 0x04, 0x80, 0x08, 0x80, 0x04,
    0x00, 0x09, 0x00, 0x04, 0x00, 0x01, 0x00, 0x04, 0x00, 0x02, 0x00, 0x04,
    0x00, 0x04, 0x00, 0x02, 0x00, 0x04, 0x00, 0x02, 0x00, 0x08, 0x00, 0x02,
    0x00, 0x08, 0x00, 0x02, 0x00, 0x10, 0x00, 0x01, 0x00, 0xf0, 0xff, 0x01,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00};
}
    dict set Assets drag mask {#define mask_width 32
#define mask_height 32
#define mask_x_hot 15
#define mask_y_hot 16
static unsigned char mask_bits[] = {
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0xfc, 0x7f, 0x00, 0x00, 0xfc, 0x7f, 0x00, 0x00, 0xfc, 0x7f, 0x00, 0x00,
    0xfc, 0x7f, 0x00, 0x00, 0xfc, 0x7f, 0x00, 0x00, 0xfc, 0x7f, 0x00, 0x00,
    0xfc, 0x7f, 0x07, 0x00, 0xfc, 0xff, 0x7f, 0x00, 0xfc, 0xff, 0xff, 0x00,
    0xfc, 0xff, 0xff, 0x00, 0xfc, 0xff, 0xff, 0x03, 0xfc, 0xff, 0xff, 0x07,
    0x80, 0xff, 0xff, 0x07, 0x80, 0xff, 0xff, 0x07, 0x80, 0xff, 0xff, 0x07,
    0x00, 0xff, 0xff, 0x07, 0x00, 0xff, 0xff, 0x07, 0x00, 0xfe, 0xff, 0x07,
    0x00, 0xfc, 0xff, 0x03, 0x00, 0xfc, 0xff, 0x03, 0x00, 0xf8, 0xff, 0x03,
    0x00, 0xf8, 0xff, 0x03, 0x00, 0xf0, 0xff, 0x01, 0x00, 0xf0, 0xff, 0x01,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00};
}
    dict set Assets drag cur {
        AAACAAEAICACAA8AEAAwAQAAFgAAACgAAAAgAAAAQAAAAAEAAQAAAAAAAAEAAAAAAAAAAAAAAgAAAAIAAAAAAAAA////AAAAAAAA
        AAAAAAAAAAAAAAAAAAAAAAAAAAAH/wAAD/+AAA//gAAf/4AAH/+AAD//wAB//8AAb//AAO/+wADu7sAA7u7AAA7uwB/u7gAf7u4A
        H+7uAB/w4AAf/AAAH/wAAB/8AAAAAAAAH/wAAB/0AAAAAAAAAAAAAAAAAAAAAAAA////////////////////////////8AB///AA
        f//gAD//4AA//8AAP//AAD//gAAf/wAAH/8AAB/+AAAf/gAAH/4AAB/AAAAfwAAAP8AAAP/AAAD/wAAB/8ABH//AAf//wAH//8AB
        ///AAf//wAH//8AB//////////////////8=
    }

}

proc ::splitlayout::cursors::Write {data suffix} {
    # Writes one embedded asset to a private temporary file.
    #  data - Bytes to write without encoding or newline translation.
    #  suffix - File extension required by the platform loader.
    # Returns: Absolute filename. Failed writes remove their partial file.
    set channel [file tempfile path splitlayout-cursor$suffix]
    try {
        fconfigure $channel -translation binary
        puts -nonewline $channel $data
        close $channel
    } on error {message options} {
        catch {close $channel}
        catch {file delete $path}
        return -options $options $message
    }
    return [file normalize $path]
}

proc ::splitlayout::cursors::Create {platform state} {
    # Materializes a cursor for the selected Tk backend.
    #  platform - Tk windowing system: win32, x11, or aqua.
    #  state - open (hover), closed (pressed), or drag (active movement).
    # Returns: A Tk cursor specification. Partial files are removed on failure.
    variable Assets
    variable Files
    set created {}
    try {
        switch -- $platform {
            aqua {
                if {$state ne {drag}} {
                    return ${state}hand
                }
                # Tk Aqua reads the image and hotspot from a Windows CUR file.
                set path [Write [binary decode base64 [dict get $Assets $state cur]] .cur]
                lappend created $path
                set cursor [list @$path]
            }
            win32 {
                set path [Write [binary decode base64 [dict get $Assets $state cur]] .cur]
                lappend created $path
                set cursor [list @$path]
            }
            x11 {
                set source [Write [dict get $Assets $state xbm] .xbm]
                lappend created $source
                set mask [Write [dict get $Assets $state mask] .xbm]
                lappend created $mask
                set cursor [list @$source $mask black white]
            }
            default {
                return -code error "unsupported windowing system '$platform'"
            }
        }
    } on error {message options} {
        foreach path $created {
            catch {file delete $path}
        }
        return -options $options $message
    }
    lappend Files {*}$created
    return $cursor
}

proc ::splitlayout::cursors::Fallback {state} {
    # Returns a portable fallback when custom cursors cannot be loaded.
    #  state - open (hover), closed (pressed), or drag (active movement).
    # Returns: Distinct built-in cursors for hover, pressed, and active-drag states.
    return [dict get {open fleur closed exchange drag icon} $state]
}

proc ::splitlayout::cursors::Get {owner state} {
    # Acquires a shared cursor lazily for a manager.
    #  owner - Stable manager object namespace, released from its destructor.
    #  state - open (hover), closed (pressed), or drag (active movement).
    # Returns: A cursor specification; filesystem failures fall back to built-in cursors.
    variable Owners
    variable Cache
    if {$state ni {open closed drag}} {
        return -code error {expected cursor state open, closed, or drag}
    }
    dict set Owners $owner 1
    if {![dict exists $Cache $state]} {
        if {[catch {Create [tk windowingsystem] $state} cursor]} {
            set cursor [Fallback $state]
        }
        dict set Cache $state $cursor
    }
    return [dict get $Cache $state]
}

proc ::splitlayout::cursors::Apply {owner widget state} {
    # Assigns a shared hand cursor, falling back if the platform loader rejects it.
    #  owner - Stable manager object namespace.
    #  widget - Existing header widget.
    #  state - open (hover), closed (pressed), or drag (active movement).
    # Returns: Nothing. Does not change application images or global cursor settings.
    variable Cache
    set cursor [Get $owner $state]
    if {[catch {$widget configure -cursor $cursor}]} {
        set cursor [Fallback $state]
        dict set Cache $state $cursor
        $widget configure -cursor $cursor
    }
}

proc ::splitlayout::cursors::Release {owner} {
    # Releases a manager's claim and removes files after the last manager is destroyed.
    #  owner - Stable manager object namespace; unknown owners are harmless.
    # Returns: Nothing. The next manager can recreate the assets on demand.
    variable Owners
    variable Cache
    variable Files
    dict unset Owners $owner
    if {[dict size $Owners]} {
        return
    }
    foreach path $Files {catch {file delete $path}}
    set Files {}
    set Cache {}
}


namespace eval ::splitlayout::focus {
    # Dispatch a primary press after the clicked widget and its class have handled it.
    proc Press {widget} {
        if {![winfo exists $widget]} {
            return
        }
        set top [winfo toplevel $widget]
        for {set path $widget} {$path ne {}} {set path [winfo parent $path]} {
            if {[lsearch -glob [bindtags $path] *::bindingsLeafClickFocus] >= 0} {
                event generate $path <<SplitlayoutFocusPane>>
                return
            }
            if {$path eq $top} {
                return
            }
        }
    }
    event add <<SplitlayoutPrimaryPress>> <ButtonPress-1>
    bind all <<SplitlayoutPrimaryPress>> {::splitlayout::focus::Press %W}
}

package provide splitlayout 0.1

namespace eval ::splitlayout {
    variable libDir [file dirname [file normalize [info script]]]

    variable _ruff_ns_opts {
        -heading {splitlayout}
        -includeprivate false
        -excludeprocs {^(CreationArguments|CreationHelp.*)$}
    }

    variable _ruff_preamble {
        ## Quick start
        ```tcl
        package require splitlayout
        namespace import ::splitlayout::splitlayout

        wm title . {Split layout example}
        wm geometry . 900x600

        splitlayout .layout -width 900 -height 600
        pack .layout -fill both -expand 1

        set root [.layout root]
        lassign [.layout split $root -orient horizontal -ratio 0.4 -keep first] left right

        set leftFrame [.layout frame $left]
        set rightFrame [.layout frame $right]

        text $leftFrame.editor -width 20 -height 10 -wrap word
        $leftFrame.editor insert end {Content in the left pane.}
        pack $leftFrame.editor -fill both -expand 1

        text $rightFrame.editor -width 20 -height 10 -wrap word
        $rightFrame.editor insert end {Content in the right pane. Drag the sash to resize.}
        pack $rightFrame.editor -fill both -expand 1
        ```

        The `splitlayout .layout ...` command returns the widget pathname. Use that pathname both as the layout command
        and with Tk geometry managers. See **Options** for the constructor settings and **Appearance and drag
        detection** for individual resource names and defaults.

        ### Command-line help
        Argparse-based public commands accept `-help`, print their descriptions and argument details to stdout,
        and return without changing the layout. Required arguments and other supplied values are ignored for help.
        Creation help allocates neither a TclOO object nor a Tk window.

        ```tcl
        splitlayout .example -help
        .layout split -help
        .layout move -help
        .layout constraints -help
        .layout constraints $left -help
        ```

        Help is available for creation and all package-defined public instance commands. Inherited TclOO and
        oo::configurable commands retain their standard interfaces. Standard TclOO `new` and `create` also recognize
        constructor help. Formatting uses argparse's `textutil::adjust` dependency from Tcllib.

        ## Layout model and handles

        ### Addressing pane content
        Pane settings belong to the retained content frame. The identifier passed to a command depends on the
        pane's current state.

        | Pane state | Identifier for [frame][splitlayout.frame], [header][splitlayout.header], [leaf][splitlayout.leaf], [constraints][splitlayout.constraints], [minsize][splitlayout.minsize], and [requiredsize][splitlayout.requiredsize] |
        |------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
        | Docked     | Leaf ID. Use `node $frame` to find it from the content frame pathname (see [node][splitlayout.node]). |
        | Floating   | Token returned by [undock][splitlayout.undock] or listed by [floating][splitlayout.floating].                                                                                                                           |
        | Hidden     | Content frame pathname returned by [hide][splitlayout.hide] or listed by [hidden][splitlayout.hidden].                                                                                                                  |

        A split ID also works with [constraints][splitlayout.constraints] and
        [requiredsize][splitlayout.requiredsize]. Use the page pathname returned by [addtab][splitlayout.addtab] for
        tab commands such as [tabtitle][splitlayout.tabtitle].

        Keep the content frame pathname to query the pane with [state][splitlayout.state] across changes
        of leaf ID or floating token. For example, a View menu can refresh its checkbutton variable in its
        `-postcommand` after the user closes a pane with `-closeaction hide`.

        ```tcl
        set consoleFrame [.layout frame $consoleLeaf]
        .layout header $consoleLeaf -closeaction hide
        set consoleVisible [expr {[.layout state $consoleFrame] ne "hidden"}]
        ```

        A pane on an unselected tab is still `docked`. A minimized floating window is still `floating`.

        ### Inspecting the layout
        Use [type][splitlayout.type] to distinguish a leaf from a split, [parent][splitlayout.parent] and
        [children][splitlayout.children] to walk the tree, and [leaves][splitlayout.leaves] to list its leaves.
        Use [frame][splitlayout.frame] to get a leaf's application content frame:
        ```tcl
        set leaf [lindex [.layout leaves] 0]
        set contentFrame [.layout frame $leaf]

        set logicalParent [.layout parent $leaf]
        set geometryContainer [.layout container $leaf]
        set actualParent [winfo parent $contentFrame]

        set layoutTree [.layout tree]
        set widgetTree [.layout widgets]
        ```

        Use [panes][splitlayout.panes] to list every pane in the manager, including panes without application
        widgets. Docked leaf IDs come first in tab order and depth-first pane order, followed by floating tokens
        and then hidden frame paths, each in registration order. Pass these identifiers directly to
        [header][splitlayout.header] to collect titles, to [frame][splitlayout.frame] for stable frame paths,
        or to [tab][splitlayout.tab] for the owning page.

        ```tcl
        set titles [lmap id [.layout panes] {
            .layout header $id -title
        }]
        set docked [.layout panes -state docked]
        set page [.layout selecttab]
        set onPage [.layout panes -tab $page -state {docked floating}]
        ```

        The `-tab` filter uses the remembered home page of floating and hidden panes. Omitting it includes all
        pages. An empty page can still own detached panes. The `-state` filter accepts any combination of
        `docked`, `floating` and `hidden` without changing the result order. An empty list matches no panes.

        Use [contents][splitlayout.contents] to list the direct application children of a pane or the entire
        layout. The result excludes content frames and splitlayout decorations. A nested manager appears as one
        widget. Query it separately to inspect its panes.

        ```tcl
        set paneWidgets [.layout contents $leaf]
        set allWidgets [.layout contents]
        ```

        For a non-root node identifier, [container][splitlayout.container] returns its parent panedwindow. Its actual
        Tk parent remains `.layout`. With handles enabled, passing the content frame pathname instead returns its pane
        wrapper. `winfo manager` reports the manager name, not the pathname of that geometry container.

        [node][splitlayout.node] maps an exact managed frame or panedwindow pathname to its node
        identifier. [locate][splitlayout.locate] accepts a descendant application widget and walks its Tk parents to
        find the containing leaf:
        ```tcl
        set leaf [.layout node $contentFrame]
        # For any existing application widget inside a content frame:
        set applicationWidget [lindex [.layout contents $leaf] 0]
        if {$applicationWidget ne {}} {
            set leaf [.layout locate $applicationWidget]
        }
        ```

        By default [locate][splitlayout.locate] searches docked leaves only. Supply `-state` to include
        detached panes. The result uses the identifiers returned by [panes][splitlayout.panes], so the same
        code can query the title and home page of a docked, floating or hidden pane.

        ```tcl
        set id [.layout locate $applicationWidget -state {docked floating hidden}]
        if {$id ne {}} {
            set title [.layout header $id -title]
            set page [.layout tab $id]
        }
        ```

        [tree][splitlayout.tree] returns nested dictionaries containing `id`, `type`, `parent`, `widget`, and
        `children`. Leaves also contain `frame`. Splits contain `panedwindow`, `orient`, and `proportions`, plus
        `ratio` when they have two children. Split `children` are nested node dictionaries in pane order.

        [widgets][splitlayout.widgets] returns nested dictionaries containing `path`, `parent`, `class`, `manager`,
        `container`, and `children`. It includes application widgets. The container is resolved for layout nodes and
        for widgets managed by pack, grid, or place; it is empty for other managers without a supported reverse lookup.

        Use [floating][splitlayout.floating] to inspect detached panes. The widget tree includes their Tk subtrees.

        Use [tree][splitlayout.tree] and [widgets][splitlayout.widgets] for inspection. To save a layout for
        [restore][splitlayout.restore], use [snapshot][splitlayout.snapshot].

        ## Creating and rearranging panes

        ### Splitting existing content
        Use [split][splitlayout.split] to subdivide the right pane from the quick-start example:
        ```tcl
        lassign [.layout split $right -orient vertical -ratio 0.65 -keep first] top bottom

        set bottomFrame [.layout frame $bottom]
        ttk::label $bottomFrame.status -text {New bottom pane}
        pack $bottomFrame.status -fill both -expand 1
        ```

        The original right-hand editor remains in `$top`, with the same widget pathname and state. `$right` now
        identifies the parent split; `$top` and `$bottom` are new leaf identifiers. `-keep second` would retain the
        editor in the second child instead. Both children are returned in pane order.

        ### Adding panes at the same level
        Use [insert][splitlayout.insert] to add a sibling beside a leaf or split that has a parent:
        ```tcl
        set middle [.layout insert $left -side after -ratio 0.25]
        set middleFrame [.layout frame $middle]
        ttk::label $middleFrame.label -text {Middle pane}
        pack $middleFrame.label -fill both -expand 1

        # The root now has three children: left, middle, and the right-hand split.
        .layout proportions $root {2 1 3}
        ```

        The new leaf receives the fraction `-ratio` of the target's current share. The default is 0.5.
        For example, if the target occupies 40% of its parent, `-ratio 0.25` gives the new pane 10% and leaves
        the target with 30%. Other siblings keep their shares. The calculation is the same for `-side before`
        and `-side after` (the default). Split the root first to insert beside one of its children.

        [proportions][splitlayout.proportions] accepts one finite positive weight per immediate child and normalizes
        the weights. The example assigns shares of 2/6, 1/6, and 3/6. For a split with exactly two children,
        [ratio][splitlayout.ratio] queries or sets the first child's fraction:
        ```tcl
        .layout ratio $right 0.7
        set fraction [.layout ratio $right]
        set shares [.layout proportions $root]
        ```

        Geometry changes settle through Tk's event loop. Immediately after setting proportions, a query can return the
        stored values before the sashes have moved.

        ### Moving panes
        [move][splitlayout.move] relocates an existing leaf while retaining its identifier, content frame, widget
        pathnames, and application state. Supply exactly one destination option:

        | Destination      | Effect                                                         |
        |------------------|----------------------------------------------------------------|
        | `-left target`   | Place the source to the left of a target leaf or split.        |
        | `-right target`  | Place the source to the right of a target leaf or split.       |
        | `-top target`    | Place the source above a target leaf or split.                 |
        | `-bottom target` | Place the source below a target leaf or split.                 |
        | `-before target` | Insert before a non-root leaf or split in its existing parent. |
        | `-after target`  | Insert after a non-root leaf or split in its existing parent.  |
        | `-tab page`      | Make the source the root of an empty notebook page.            |

        For example, in the layout built above:
        ```tcl
        # Insert the middle pane above the bottom pane in the existing vertical split.
        .layout move $middle -top $bottom

        # Insert it before the entire right-hand region in the root split.
        .layout move $middle -before $right
        ```

        Edge destinations reuse the target's parent when it already has the required orientation. Otherwise, a target
        leaf becomes a new split containing the source and a new leaf for the target's existing content. This follows
        [split][splitlayout.split]'s identifier semantics: the target identifier now denotes a split. Use
        [children][splitlayout.children], [leaves][splitlayout.leaves], or [locate][splitlayout.locate] to obtain the
        new target-content leaf identifier. If the target is already a split, a new parent split is created around the
        source and target subtree; the target keeps its identifier unless source removal leaves it with a sole child
        and normal collapse promotes that child. A split target may contain the source, including the root. For
        example, `.layout move $source -right [.layout root]` places the source beside the remaining layout in a new
        horizontal root (see [move][splitlayout.move], [root][splitlayout.root]). The source
        identifier remains unchanged and is also the command's return value.

        For example, a perpendicular move in a two-pane horizontal layout changes it to a vertical layout:
        ```tcl
        splitlayout .example
        pack .example -fill both -expand 1
        lassign [.example split [.example root] -orient horizontal] a b
        set moved [.example move $a -top $b]
        # moved equals a; b is now the root vertical split.
        ```

        `-before` and `-after` always use the existing parent orientation. They can describe a sash destination without
        pixel coordinates: insertion at a sash is `-before` its following child or `-after` its preceding child. A
        split target may contain the source; moving beside that ancestor moves the source outside its
        subtree. Insertion beside the root is an error, except that any move to oneself is a no-op.

        Reordering within the same parent preserves the pane weights associated with each node. Other moves divide the
        target's share equally between the source and target. Remaining siblings in the source parent retain their
        relative weights. If only one child remains there, it replaces the old parent after insertion; that old parent
        identifier becomes invalid. Query [root][splitlayout.root] again after a move that can collapse the root.

        Moving to oneself or to an already adjacent position with the requested orientation does nothing. Invalid
        arguments are rejected before modifying the layout. A structural move cancels an active deferred sash gesture,
        rebuilds geometry once, and lets geometry settle through the normal event loop. No application content is
        destroyed.

        [move][splitlayout.move] changes pane placement; [swap][splitlayout.swap] exchanges content at two existing
        positions.

        ### Swapping and removing content
        The following operations continue the example above:
        ```tcl
        # Exchange complete content frames across different nesting levels.
        .layout swap $left $bottom

        # Remove the middle pane and all widgets it contains.
        set survivingParent [.layout remove $middle]

        # Keep top, destroy its sibling subtree, and replace their parent with top.
        .layout retain $top
        ```

        [swap][splitlayout.swap] exchanges content frames; node identifiers continue to identify the same logical
        positions. Cached frame and application-widget pathnames remain valid, but may now belong to a different leaf.

        [remove][splitlayout.remove] destroys the requested subtree. If its parent has only one child left, that child
        replaces the parent. [retain][splitlayout.retain] destroys all siblings of the retained node and collapses its
        immediate parent; it does not collapse all ancestors. Retaining the root does nothing.

        Use [clear][splitlayout.clear] to clear the selected page:
        ```tcl
        set root [.layout clear]
        ```

        Previously removed node identifiers are invalid. Use the return values or query the layout again after
        structural changes. To destroy the entire layout, use `.layout destroy` or `destroy .layout`.

        ### How layout operations change IDs
        Each box represents a logical node. A split encloses its children in pane order. In a leaf label such as `a /
        A`, `a` is the node ID held in `$a` and `A` stands for the pathname returned by `$layout frame $a` (see
        [frame][splitlayout.frame]). Follow the letter for the application widget you want to keep.  Each example
        starts independently; the labels stand for returned values rather than literal IDs.

        For the two-pane examples, run this setup once per alternative. Destroy `.identity` before repeating it:

        ```tcl
        set layout [::splitlayout::splitlayout .identity]
        set r [$layout root]
        lassign [$layout split $r -orient horizontal] a b
        ```

        #### Split or insert
        Choose one command from this starting state:

        ```tcl
        # Subdivide a. Returns two new leaf IDs in pane order.
        lassign [$layout split $a -orient vertical -keep first] x y

        # Alternatively, insert beside a. Returns one new leaf ID.
        set x [$layout insert $a -side after]
        ```

        ``` -caption {Subdividing a leaf or inserting a sibling} diagram
        Before
        +----------------------+
        | r horizontal         |
        |                      |
        | +-------+  +-------+ |
        | | a / A |  | b / B | |
        | +-------+  +-------+ |
        +----------------------+

        After split                    After insert
        +---------------------------+  +---------------------------------+
        | r horizontal              |  | r horizontal                    |
        |                           |  |                                 |
        | +------------+  +-------+ |  | +-------+  +-------+  +-------+ |
        | | a vertical |  | b / B | |  | | a / A |  | x / C |  | b / B | |
        | |            |  +-------+ |  | +-------+  +-------+  +-------+ |
        | | +-------+  |            |  +---------------------------------+
        | | | x / A |  |            |
        | | +-------+  |            |
        | |            |            |
        | | +-------+  |            |
        | | | y / C |  |            |
        | | +-------+  |            |
        | +------------+            |
        +---------------------------+
        ```

        In the split, `a` becomes a vertical split and `x` now owns frame A. In the insertion, `a` still owns A. Both
        operations create frame C.

        #### Swap or move within a split

        ```tcl
        # Exchange frames. Returns the empty string.
        $layout swap $a $b

        # Alternatively, reorder the leaves. Returns $a.
        $layout move $a -after $b
        ```

        ``` -caption {Swapping content or reordering leaves} diagram
        Before
        +----------------------+
        | r horizontal         |
        |                      |
        | +-------+  +-------+ |
        | | a / A |  | b / B | |
        | +-------+  +-------+ |
        +----------------------+

        After swap                After move
        +----------------------+  +----------------------+
        | r horizontal         |  | r horizontal         |
        |                      |  |                      |
        | +-------+  +-------+ |  | +-------+  +-------+ |
        | | a / B |  | b / A | |  | | b / B |  | a / A | |
        | +-------+  +-------+ |  | +-------+  +-------+ |
        +----------------------+  +----------------------+
        ```

        The frames appear in the same order after either operation. Only the move changes the order returned by
        `$layout children $r` (see [children][splitlayout.children]).

        #### Move between two splits

        ```tcl
        lassign [$layout split $a -orient vertical] x y
        lassign [$layout split $b -orient vertical] u v
        $layout move $x -before $v    ;# Returns $x.
        ```

        ``` -caption {Moving between splits and promoting a survivor} diagram
        Before
        +--------------------------------+
        | r horizontal                   |
        |                                |
        | +------------+  +------------+ |
        | | a vertical |  | b vertical | |
        | |            |  |            | |
        | | +-------+  |  | +-------+  | |
        | | | x / A |  |  | | u / B |  | |
        | | +-------+  |  | +-------+  | |
        | |            |  |            | |
        | | +-------+  |  | +-------+  | |
        | | | y / C |  |  | | v / D |  | |
        | | +-------+  |  | +-------+  | |
        | +------------+  +------------+ |
        +--------------------------------+

        After move
        +---------------------------+
        | r horizontal              |
        |                           |
        | +-------+  +------------+ |
        | | y / C |  | b vertical | |
        | +-------+  |            | |
        |            | +-------+  | |
        |            | | u / B |  | |
        |            | +-------+  | |
        |            |            | |
        |            | +-------+  | |
        |            | | x / A |  | |
        |            | +-------+  | |
        |            |            | |
        |            | +-------+  | |
        |            | | v / D |  | |
        |            | +-------+  | |
        |            +------------+ |
        +---------------------------+
        ```

        The moved leaf `x` keeps frame A. Its old parent `a` has only one child left and collapses:
        `y` takes its place under `r`. The split ID `a` expires; `y` and its frame C survive.

        ### Nested managers
        A leaf can contain another splitlayout instance as ordinary application content:

        ```tcl
        set outer [splitlayout .outer -draghandles true]
        set hostLeaf [$outer root]
        set content [$outer frame $hostLeaf]
        set inner [splitlayout $content.inner -draghandles true -opaqueresize false]
        pack $inner -fill both -expand 1
        lassign [$inner split [$inner root]] first second
        ```

        Each instance owns its tree, gesture state, previews, and floating tokens. Starting a drag on an inner header
        rearranges only the inner layout. Starting on the containing outer header moves the complete inner manager
        with its content frame. An outer drop over the inner layout targets the containing outer leaf. An inner drop
        outside the inner hull undocks that inner leaf, even if the pointer is still inside the outer manager.
        Individual leaves cannot be transferred between managers; docking accepts only the originating manager's
        floating tokens. An active grab prevents another manager from starting a competing content drag.

        Undocking or redocking a containing leaf updates the actual owner toplevel of all nested managers, including
        hidden instances. Stale gestures are cancelled, owner event bindings move to the new toplevel, and subsequent
        deferred sash previews use that window as their transient owner. Independently floating descendants keep
        their own toplevel ownership. Mapping and gesture entry also refresh ownership after external Tk promotion.
        Removing the containing content destroys its nested managers and their owned floating windows.

        Minimum sizes are independent between instances. The outer manager does not infer constraints from embedded
        application widgets. To constrain the host leaf, set its content minimum from the inner root's
        [requiredsize][splitlayout.requiredsize], adding any hull padding or other surrounding widgets, and refresh it
        when the inner requirements change.

        ## Notebook workspaces
        The first `addtab title` assigns the existing tree to a tab (see [addtab][splitlayout.addtab]). By
        default each further call creates a root leaf. [tabs][splitlayout.tabs] lists stable page pathnames, `selecttab
        ?page?` queries or selects a page, and `root ?page?` returns the selected or specified root (see
        [selecttab][splitlayout.selecttab], [root][splitlayout.root]). For example:
        ```tcl
        set transient [.layout addtab Transient]
        set ac [.layout addtab AC]
        set plot [lindex [.layout leaves [.layout root $transient]] 0]
        .layout move $plot -right [.layout root $ac]
        set page [.layout tab $plot]
        set title [.layout tabtitle $page]
        ```

        [tab][splitlayout.tab] returns the page pathname without selecting it, even when several tabs share a
        title. Pass a leaf or split ID, a floating token or a hidden frame pathname. Floating and hidden panes
        report their remembered home page. In a plain layout the result is empty. For a widget inside a docked
        pane, use [locate][splitlayout.locate] to obtain its leaf ID first.

        Commands accepting node IDs can operate across pages. With no node argument, [tree][splitlayout.tree],
        [leaves][splitlayout.leaves] and [clear][splitlayout.clear] apply to the selected page. Hidden and floating
        content remembers its home page for implicit restoration, even if a different tab is selected. Ordinary pages
        receive a fresh root leaf when their last pane leaves.  Once the notebook exists, adding a page or its first
        leaf preserves the mapping of existing panes.  Tree edits rebuild the affected pages. For example, splitting a
        pane on a background tab or deleting that tab keeps panes on the selected tab mapped. Docking a floating pane
        into another tab updates the destination tree and both tabs' close buttons.

        ### Starting without a root
        `-empty` allows the layout to have zero leaves. With `splitlayout .layout -empty`, the hull exists
        immediately. Before the first leaf is added, [root][splitlayout.root], [leaves][splitlayout.leaves],
        [tree][splitlayout.tree] and [clear][splitlayout.clear] return the empty string. Use
        [addleaf][splitlayout.addleaf] to create the first content frame. Once a root exists, use
        [split][splitlayout.split] or [insert][splitlayout.insert] to add panes.

        ```tcl
        set workspace [::splitlayout::splitlayout .workspace -empty]
        set plot [$workspace addleaf]
        set main [$workspace addtab Main]
        set comparison [$workspace addtab Comparison -empty]
        $workspace move $plot -tab $comparison
        # Main now has zero leaves. Comparison's root is the original plot.
        ```

        **The first tab inherits the layout.** It adopts the current tree, including pane IDs and content frames, and
        inherits the constructor's permission to have zero leaves. You may also opt in when creating the first tab with
        `addtab Main -empty` on an ordinary manager (see [addtab][splitlayout.addtab]). A populated tree is adopted
        intact. An unused default root leaf is discarded so a fresh manager can still create its first tab empty.

        **Later tabs choose independently.** `addtab title` creates one root leaf and replaces the last departing pane
        with a placeholder (see [addtab][splitlayout.addtab]). `addtab title -empty` starts with zero leaves (see
        [addtab][splitlayout.addtab]). Moving, hiding, undocking or removing its last pane leaves the page empty and
        selectable. An empty page is a single drop target.  `move $leaf -tab $page` and `dock $floating -tab $page`
        place the incoming pane at its root (see [move][splitlayout.move], [dock][splitlayout.dock]).  `addleaf $page`
        creates a fresh leaf there without changing the selected tab (see [addleaf][splitlayout.addleaf]).

        ### Tab page management
        By default (`-tabmanagement native`) the pane tree is packed into its native notebook page. If a page
        background flashes during tab switches, try `independent` when creating the manager that owns the tabs.

        ```tcl
        set plots [splitlayout .plots -tabmanagement independent -draghandles true]
        pack $plots -fill both -expand 1
        set first [$plots addtab First]
        set second [$plots addtab Second]
        $plots selecttab $second
        ```

        The notebook still handles labels, selection, scrolling and tab placement. Its empty pages supply the
        tab identifiers and geometry. A persistent viewport covers the native page area. Splitlayout uses
        `place` to show only the selected pane tree inside it. Inactive trees remain unmapped. This can
        reduce flicker on repeated switches. A new widget may still expose its background on first display.

        Both modes use the same page identifiers in [tabs][splitlayout.tabs], [selecttab][splitlayout.selecttab]
        and [container][splitlayout.container]. Use [frame][splitlayout.frame] for application content. The
        internal frame used for placement is private. Query the creation setting with `configure -tabmanagement`.
        It cannot be changed on an existing manager. A [snapshot][splitlayout.snapshot] can be restored in either
        mode. The receiving manager keeps its own setting (see [restore][splitlayout.restore]).

        ### Reordering tabs
        Use `movetab $page -before $other` or `movetab $page -after $other` to reorder the tab strip (see
        [movetab][splitlayout.movetab]). The selected page, pane IDs, and split proportions survive the move. To
        reorder with the mouse, press a tab label and drag to either half of another label. The insertion line shows
        where release will place the tab.  Escape or release outside a label cancels. A click selects the tab.

        Hold a dragged header over a tab label briefly to open that page. Drop inside it using the ordinary centre,
        edge, outer rim and sash destinations. Hovering alone never commits a change. Releasing over a label leaves
        both trees intact; Escape restores the starting page. The usual movement, boundary and subtree constraints
        apply to both trees before a drop commits.

        ### Adding tabs with the + button
        The + button follows the last notebook tab. Clicking it selects a new empty page with the first available title
        in the sequence Tab 1, Tab 2, and so on. A rootless layout also shows +, including after deletion of the last
        tab. A populated plain layout enters notebook mode with [addtab][splitlayout.addtab].

        Set `-tabaddbutton false` to hide the button. Set `-tabaddcommand` to a Tcl command prefix to replace the whole
        action. The prefix runs in the global namespace with the layout pathname appended. It controls creation,
        naming and selection. An empty prefix restores the built-in action. For example, to start editing a custom
        page title immediately:
        ```tcl
        proc addPlotTab {layout} {
            set page [$layout addtab "New plot" -empty]
            $layout selecttab $page
            $layout edittab $page
        }
        $workspace configure -tabaddcommand addPlotTab
        ```

        On the workspace created above, supply application-owned Tk images for the add button and both close states:
        ```tcl
        $workspace configure -buttonimages [dict create tabadd $plusImage tabclose $closeImage]
        $workspace configure -buttonimages [dict create tabclosedisabled $disabledCloseImage]
        $workspace configure -buttonimages {tabadd {} tabclose {} tabclosedisabled {}}
        ```

        Each empty value restores that symbol's built-in image. Protected tabs use the disabled symbol. Hover mode
        reserves the dimensions of the corresponding close image. Larger add or scroll images increase the common
        button size and the space reserved for the controls. The application owns the supplied images.

        ### Renaming a tab
        Double-click the tab title to edit it in place. Return accepts a valid title or leaves it open for correction.
        Clicking elsewhere keeps a valid title and discards an invalid one. Escape
        cancels. Use `edittab $page` to open the same editor from application code (see
        [edittab][splitlayout.edittab]). Set `-tabrename false` to disable interactive editing and discard an open
        edit. Use `tabtitle $page` to read the committed label or `tabtitle $page $text` to set it, even when
        interactive editing is disabled (see [tabtitle][splitlayout.tabtitle]). An empty string clears the label.
        Changing the title preserves the page pathname and its content.

        Set `-tabrenamevalcommand` to a command prefix to check a proposed label. For example, to require
        distinct tab labels on rename, skip the page being edited when comparing labels.

        ```tcl
        proc uniqueTabTitle {layout page oldTitle newTitle} {
            foreach other [$layout tabs] {
                if {$other ne $page && [$layout tabtitle $other] eq $newTitle} {
                    return 0
                }
            }
            return 1
        }
        $workspace configure -tabrenamevalcommand uniqueTabTitle
        ```

        Both title validators run before a change. See [Validating titles].

        ### Deleting a tab
        `deletetab $page` destroys its docked tree and every hidden or individually floating pane whose remembered home
        is that page (see [deletetab][splitlayout.deletetab]). A pane already moved or redocked into another page
        belongs to that page. All affected content frames and split nodes are checked for `-nodestroy` before
        deletion. If any are protected, the command raises a constraint error and the entire tab survives.

        By default, hovering over a tab reveals a close cross at the trailing edge of its label. Press and release on
        the same cross to delete that page, including when another page is selected. Releasing elsewhere or pressing
        Escape cancels. Drag the label text to reorder. Once the drag crosses the threshold, the cursor changes to the
        same hand holding a window used for pane drags. A protected tab remains selectable and shows a disabled
        cross. The cross uses [deletetab][splitlayout.deletetab] and its destruction constraints; the pane header's
        `-closeaction` applies only to individual panes.

        Set `-tabclosebutton` to `hover` (default), `always`, or `none` at construction or with `configure`. Hover
        reserves the same space as always so labels stay still. None removes that space.  Deleting the last tab leaves
        a plain, rootless manager. Use [addleaf][splitlayout.addleaf] to populate it directly, or `addtab title` to
        start a new notebook (see [addtab][splitlayout.addtab]).

        ### Move to an empty tab
        For this example, start with a fresh manager and its unused initial leaf:

        ```tcl
        set layout [::splitlayout::splitlayout .tabs]
        set home [$layout addtab Home -empty]
        set dest [$layout addtab Plots -empty]
        set a [$layout addleaf $home]
        $layout move $a -tab $dest    ;# Returns $a.
        ```

        ``` -caption {Transferring the root leaf between tabs} diagram
        Before                      After move
        +-----------+  +-------+    +-------+  +-----------+
        | Home      |  | Plots |    | Home  |  | Plots     |
        |           |  |       |    |       |  |           |
        | +-------+ |  | empty |    | empty |  | +-------+ |
        | | a / A | |  +-------+    +-------+  | | a / A | |
        | +-------+ |                          | +-------+ |
        +-----------+                          +-----------+
        ```

        The outer boxes here are pages. The root of Home becomes empty, and `$layout root $dest`
        returns `$a` (see [root][splitlayout.root]). Frame A can still be addressed through the same leaf ID.

        ### Floating managed content
        [undock][splitlayout.undock] promotes an existing leaf's content frame to a native window, removes its leaf
        from the docked tree, and collapses a parent with only one remaining child. The application widgets, paths,
        bindings, and content state are retained. [dock][splitlayout.dock] returns that owned content to a new
        leaf. Arbitrary windows and other managers' floating content are not accepted. For mouse-driven docking and
        undocking, see Dragging panes.

        ```tcl
        set manager [splitlayout .waveforms]
        lassign [$manager split [$manager root]] leaf target
        set content [$manager frame $leaf]
        set floating [$manager undock $leaf -title "Waveform" -geometry 600x400+100+100]

        # The content frame is now itself the native toplevel.
        wm title $content "Floating waveform"
        set info [$manager floating $floating]
        set allFloating [$manager floating]

        # Return it beside an existing leaf or split; the original leaf ID has expired.
        set newLeaf [$manager dock $floating -right $target]
        ```

        The docking destinations are `-left`, `-right`, `-top`, `-bottom`, `-before`, and `-after`, with the same
        placement rules as [move][splitlayout.move]. Use `-tab page` to dock as the root of an empty page. Specify at
        most one. Edge destinations accept leaves or splits; sibling destinations require a non-root target. Docking
        reuses a matching parent orientation, converts a leaf target into a split when necessary, or wraps a split
        target in a new parent. Existing pane shares are divided equally at the insertion point.

        Use `hide leaf` to release the pane's space while retaining its content frame and widgets (see
        [hide][splitlayout.hide]). The returned frame pathname doubles as its hidden token. Use
        [hidden][splitlayout.hidden] to list these frames. By default, [show][splitlayout.show] restores the
        state at the time of hiding. A docked pane returns to its remembered position. A floating pane reopens
        directly with its saved title, geometry and native close policy. Its docking position is kept for later.
        Minimized or withdrawn windows reopen normally so the user can see them.

        ```tcl
        set frame [$layout hide $token]
        set newToken [$layout show $frame]
        $layout hide $newToken
        set leaf [$layout show $frame -state docked]
        ```

        Use `-state docked` to force docking or `-state floating` to open a separate window. A pane hidden
        while docked uses the default window title and close policy of [undock][splitlayout.undock] when
        opened as a window. The `-noundock` constraint prevents this conversion. Docking checks the destination
        subtree limits. A refused show leaves the pane hidden for retry. Use `remove frame` to discard hidden
        content (see [remove][splitlayout.remove]).

        Use `header leaf -closeaction hide` to make its header cross hide the content, `destroy` (the default) to
        delete it, or `none` to disable the button (see [header][splitlayout.header]). The setting follows the
        content. The separate `-nohide` flag blocks hiding from either the header or the command. A pane protected only
        by `-nodestroy` can be hidden. Floating headers follow the same rules; the native window close button follows
        `-onclose`.

        With no destination, [dock][splitlayout.dock] tries the sibling positions saved by
        [undock][splitlayout.undock], nearest first, with the original orientation and relative order (following
        siblings take precedence at equal distance). The first surviving sibling node is used, including if it has
        become a split. Node identity represents a position: swapping its content does not invalidate it. If it has
        moved, docking follows that node at its current location. Deleted anchors are skipped. Returning to the
        original split restores the floating pane's share at undock time. The remaining panes divide the rest according
        to their current proportions. If the split collapsed, docking restores the saved division beside the promoted
        sibling. Minimum sizes may limit the resulting sash positions.  Explicit destinations, relocated anchors in
        other splits, and fallback positions use ordinary insertion sizing.  If no anchor remains,
        [dock][splitlayout.dock] places the content to the right of the current root. Undocking the sole root of a
        layout that allows zero leaves makes it rootless. Implicit docking then makes the returning pane its root. An
        ordinary layout creates an empty placeholder leaf. An implicit dock replaces that placeholder if it is still
        the root, has no header title, and its content frame has no child widgets. If you populate it, both contents
        are retained. Explicit destinations always follow the requested placement instead of replacing the placeholder.

        [undock][splitlayout.undock] accepts `-title` (default `splitlayout`), `-geometry` (default current content
        size and position), and `-onclose dock|destroy` (default `dock`). The native close button therefore returns
        content to the current layout by default, trying its remembered position before using the fallback
        destination. Use `-onclose destroy` to discard the content on close, or `$manager remove $floating` to destroy
        it explicitly (see [remove][splitlayout.remove]). `$manager clear` and removing the docked root clear only the
        docked tree; floating windows remain owned by the manager (see [clear][splitlayout.clear]). Destroying the
        manager or an actual Tk ancestor destroys all owned floating windows as well. Direct destruction of a floating
        frame removes its record.

        Floating tokens are opaque, manager-specific handles. They expire on docking or removal, and must not be
        reused. [floating][splitlayout.floating] lists these tokens; `floating $token` returns a
        dictionary with `id`, `frame`, `title`, `geometry`, `state`, and `onclose` (see
        [floating][splitlayout.floating]). `frame $token` returns the retained frame (see
        [frame][splitlayout.frame]). [tree][splitlayout.tree], [leaves][splitlayout.leaves] and [node][splitlayout.node]
        exclude floating content. Use `locate $widget -state floating` to retrieve a floating token from
        a descendant widget (see [locate][splitlayout.locate]).
        [widgets][splitlayout.widgets] still exposes its actual Tk ancestry and `wm` geometry manager.

        Content frames are **classic `labelframe` widgets with class `Frame`**, borderless while docked, because Tk's
        `wm manage` cannot promote `ttk::frame`. The hull, panedwindows, and header buttons retain their ttk behavior;
        leaf wrappers use classic frames for configurable borders. Code using `frame $leaf` for
        `pack`, `grid`, or child creation continues to work; ttk-only frame options such as `-style` are no longer
        available on that content frame (see [frame][splitlayout.frame]). Place themed widgets inside it when
        needed. Actual parentage remains the layout hull throughout the round trip.

        Tk default bindtags follow the changed toplevel. The manager also retargets explicit bindtag entries naming the
        old toplevel, restoring unchanged custom lists on docking and preserving other edits made while
        floating. Binding scripts containing literal window paths are not rewritten. Applications that cache `winfo
        toplevel` should query it again after a docking transition. Preserve manager-owned bindtags if changing a
        floating frame's bindtags directly.

        Window promotion uses Tk's `wm manage`/`wm forget`, so native activation, positioning, and decorations depend
        on the platform/window manager. Invalid destinations are rejected before unmanaging the floating
        window. Failure to promote or apply the requested geometry restores the docked layout. Windows and Aqua
        behavior should be verified on their native Tk builds; X11 test results alone do not establish macOS
        compatibility.

        #### Undock and dock
        Start with three leaves so two siblings remain docked while A is away.

        ```tcl
        set layout [::splitlayout::splitlayout .detach]
        lassign [$layout split [$layout root]] a b
        set c [$layout insert $b]
        set frameA [$layout frame $a]
        set f [$layout undock $a]     ;# Returns a floating token.
        set x [$layout dock $f]       ;# Returns a new docked leaf ID.
        ```

        ``` -caption {Public handles during undock and dock} diagram
        Before
        +---------------------------------+
        | r horizontal                    |
        |                                 |
        | +-------+  +-------+  +-------+ |
        | | a / A |  | b / B |  | c / C | |
        | +-------+  +-------+  +-------+ |
        +---------------------------------+

        After undock              Floating window
        +----------------------+  +-------+
        | r horizontal         |  | f / A |
        |                      |  +-------+
        | +-------+  +-------+ |
        | | b / B |  | c / C | |
        | +-------+  +-------+ |
        +----------------------+

        After dock
        +---------------------------------+
        | r horizontal                    |
        |                                 |
        | +-------+  +-------+  +-------+ |
        | | x / A |  | b / B |  | c / C | |
        | +-------+  +-------+  +-------+ |
        +---------------------------------+
        ```

        While floating, `$layout frame $f` returns `$frameA` and `a` has expired (see [frame][splitlayout.frame]). On
        docking, `f` expires and `$layout frame $x` returns the same pathname (see [frame][splitlayout.frame]). The
        example uses the remembered position with its original siblings still present.

        #### Hide and show

        ```tcl
        set a [$layout node $frameA]     ;# Current leaf after docking above.
        set frameA [$layout hide $a]  ;# Returns the content frame pathname.
        set x [$layout show $frameA]  ;# Returns a new docked leaf ID.
        ```

        ``` -caption {Public handles during hide and show} diagram
        Before
        +---------------------------------+
        | r horizontal                    |
        |                                 |
        | +-------+  +-------+  +-------+ |
        | | a / A |  | b / B |  | c / C | |
        | +-------+  +-------+  +-------+ |
        +---------------------------------+

        After hide                Hidden
        +----------------------+  +---------+
        | r horizontal         |  | frame A |
        |                      |  +---------+
        | +-------+  +-------+ |
        | | b / B |  | c / C | |
        | +-------+  +-------+ |
        +----------------------+

        After show
        +---------------------------------+
        | r horizontal                    |
        |                                 |
        | +-------+  +-------+  +-------+ |
        | | x / A |  | b / B |  | c / C | |
        | +-------+  +-------+  +-------+ |
        +---------------------------------+
        ```

        While hidden, frame A is unmapped and its pathname is the handle accepted by [show][splitlayout.show]. The
        original leaf ID `a` expires on hide. After show, `$layout frame $x` returns `$frameA` (see
        [frame][splitlayout.frame]).

        ## Sizing and constraints

        ### Minimum content sizes
        ```tcl
        set manager [splitlayout .sizing]
        set leaf [$manager root]
        $manager minsize $leaf 200 120
        puts [$manager minsize $leaf]                ;# 200 120 (content area)
        puts [$manager requiredsize [$manager root]] ;# Recursive outer minimum
        $manager minsize $leaf 0 0                   ;# Clear the content-area minimum
        ```

        `minsize id ?width height?` accepts a docked leaf ID, floating token, or hidden frame (see
        [minsize][splitlayout.minsize]). Both dimensions must be supplied together as nonnegative integer pixels; the
        default is `{0 0}`. Splits have calculated requirements, not independently assignable minima. Values belong to
        content: they follow swaps, moves, the child selected by `split -keep`, and undocking/redocking (see
        [split][splitlayout.split]). A newly created leaf starts at `{0 0}`. Removing content removes its stored
        minimum.

        `requiredsize id` accepts a leaf, split, floating token, or hidden frame and returns `{width height}` (see
        [requiredsize][splitlayout.requiredsize]). It adds header/button space and leaf borders to the content
        minimum. For a horizontal split, child widths and themed sash widths are summed and the largest child height is
        used. Vertical splits use the opposite axes. Each split's structure border and padding are added when
        enabled. Removing, inserting, or moving children updates the calculated requirement. The query excludes the
        manager hull's padding/border, native window decorations, and application widget requests. It works before
        mapping; sash dimensions come from the active ttk theme without modifying its styles.

        With explicit minima configured, requested proportions are fitted to available space while respecting child
        requirements. Both live and deferred sash gestures stop at the adjacent panes' feasible limits. When the parent
        is too small, child requirements along each split axis are compressed proportionally; requested minima are
        retained and apply again when space becomes available. A cross-axis shortage likewise cannot satisfy the
        requested minimum. Very small allocations may leave no visible content after sashes and decoration consume the
        available pixels. Setting `{0 0}` clears the content requirement; enabled headers and borders still require
        space. Layouts that have never been assigned minima retain their existing sash behavior.

        Floating windows receive `wm minsize` based on their content and decoration. Header visibility, image sizes,
        border settings, and theme changes refresh constraints through the normal idle geometry pass. The manager does
        **not** set `wm minsize` on the application's owning toplevel: applications can use
        [requiredsize][splitlayout.requiredsize] and account for their other widgets if they want to enforce a window
        minimum. Native window-manager behavior remains platform-dependent. Tk may report a larger minimum than
        requested because of native window limits. In particular, Windows can report a positive minimum width after
        setting `wm minsize` to `0 0`, and its reported limits can change when a window is first
        mapped. [requiredsize][splitlayout.requiredsize] reports the manager's calculated requirement, not the native
        effective window minimum. Constraints cover manager operations and gestures; direct modifications through the
        exposed native panedwindow command bypass the manager until its next geometry application.

        ### Resizing
        Choose a sash resizing mode at construction or through `configure`.
        ```tcl
        # Live resizing on every motion (default)
        .layout configure -opaqueresize true -resizeinterval 0

        # Throttled live resizing, with at least 16 ms between motion updates
        .layout configure -opaqueresize true -resizeinterval 16

        # Deferred resizing with a preview
        .layout configure -opaqueresize false -sashpreview window
        ```

        In throttled mode the first motion moves the sash immediately. During each interval only the latest
        pointer position is retained. Release applies its position immediately, even during an interval.
        Escape discards pending motion and keeps the last applied position. Changing the interval during a live
        drag also cancels the gesture. As with unrestricted resizing, only a release that changed the sash
        reports a `proportions` operation. Throttling can reduce intermediate redraws in nested layouts.
        It does not synchronize widget painting or limit resizing of the toplevel.

        Deferred mode preserves the interval for the next live drag. Dragging changes only the preview target.
        Releasing the mouse commits the sash position and resizes the content. Escape cancels the gesture.
        Changing layout structure or resizing mode, unmapping the pane, or changing geometry in a way that
        invalidates the gesture also cancels it.

        | Preview mode | Behavior                                                            |
        |--------------|---------------------------------------------------------------------|
        | `window`     | Uses a temporary borderless transient toplevel for the sash marker. |
        | `inline`     | Uses a frame inside the layout for the sash marker.                 |
        | `none`       | Defers resizing without displaying a marker.                        |

        Preview motion is coalesced at idle. `window` can reduce content exposures on composited desktops, but
        appearance depends on Tk and the window manager; it does not guarantee atomic repainting of application
        widgets.

        ### Protecting the last docked pane
        Set `-protectlastpane true` to keep at least one existing docked pane on each populated page. The
        default is `false`. Floating and hidden panes do not count. A page created with `-empty` may start
        empty. Protection begins when it receives its first pane.

        ```tcl
        set plots [splitlayout .plots -draghandles true -protectlastpane true]
        ```

        The last pane's close and undock buttons are disabled. [remove][splitlayout.remove],
        [hide][splitlayout.hide], [undock][splitlayout.undock] and a cross-page [move][splitlayout.move]
        cannot take the last pane away. [clear][splitlayout.clear] and removal of the entire root also
        discard every docked pane and are blocked. These operations raise a
        `SPLITLAYOUT CONSTRAINT -protectlastpane` error. Splitting or adding a pane restores the usual
        actions, subject to other constraints. [deletetab][splitlayout.deletetab] can still delete the whole page.

        ### Per-node constraints
        Use `constraints id` to query settings including defaults, `constraints id option` to query one value, and
        `constraints id option value ...` to change several settings atomically (see
        [constraints][splitlayout.constraints]). Floating tokens and hidden frame pathnames are accepted for content
        flags. Constraints are independent between manager instances, including nested managers.

        ```tcl
        set manager [splitlayout .constrained]
        lassign [$manager split [$manager root]] editor output
        $manager constraints $editor -locked true -nodestroy true
        $manager constraints [$manager root] -minleaves 2 -maxleaves 6 -maxdepth 3
        puts [$manager constraints $editor -nomove]
        $manager constraints $output -noresize true
        ```

        | Option        | Default                   | Applies to                  | Meaning                                                                                |
        |---------------|---------------------------|-----------------------------|----------------------------------------------------------------------------------------|
        | `-nomove`     | false                     | Leaf / floating content     | Reject direct [move][splitlayout.move] and either operand of [swap][splitlayout.swap]. |
        | `-noundock`   | false                     | Leaf / floating content     | Reject undocking this content.                                                         |
        | `-nodestroy`  | false                     | Any node / floating content | Reject deletion of protected content or an explicitly protected split.                 |
        | `-noresize`   | false                     | Any node / floating content | Lock sash-driven allocation changes; this is not a fixed pixel size.                   |
        | `-locked`     | false                     | Leaf / floating content     | Set movement flags and block adjacent move/dock destinations.                          |
        | `-nohide`     | `false`                   | Leaf / detached content     | Prevent hiding this pane.                                                              |
        | `-lockedside` | `{left right top bottom}` | Leaf / floating content     | Edges blocking incoming move/dock placement while locked.                              |
        | `-minleaves`  | 1                         | Docked node                 | Minimum descendant leaf count while this subtree is retained.                          |
        | `-maxleaves`  | -1                        | Docked node                 | Maximum descendant leaf count; -1 means unlimited.                                     |
        | `-maxdepth`   | -1                        | Docked node                 | Maximum depth below the node; -1 means unlimited.                                      |

        #### What follows a pane during swap and move
        `swap a b` exchanges the two content frames (see [swap][splitlayout.swap]). The leaf IDs stay in their original
        positions.  `move leaf ...` relocates the source leaf with its ID and frame (see
        [move][splitlayout.move]). Both commands preserve the application widgets inside each surviving frame.

        | Setting                                                                                                              | During a swap                                                             | During a move                                                                |
        |----------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------|------------------------------------------------------------------------------|
        | `-nomove`, `-noundock`, `-nohide`, `-locked`, `-lockedside`                                                          | Belong to the content frame. A move lock on either frame blocks the swap. | Follow the source frame when movement is allowed.                            |
        | `-nodestroy`, `-noresize` on a leaf                                                                                  | Follow the content frame to the other leaf.                               | Travel with the source frame.                                                |
        | `-nodestroy`, `-noresize` on a split                                                                                 | Stay on that split.                                                       | Stay on that split while it exists.                                          |
        | `-minleaves`, `-maxleaves`, `-maxdepth`                                                                              | Stay on the logical node, including when set on a leaf.                   | Travel with the source leaf ID. Affected subtrees must satisfy their limits. |
        | [minsize][splitlayout.minsize] and per-content [header][splitlayout.header] and [leaf][splitlayout.leaf] options     | Follow the content frame to the other leaf.                               | Travel with the source frame, including across notebook pages.               |
        | Manager defaults and appearance (e.g. `-headeropts -buttons`, `-headeropts -closeaction`, `-headeropts -titlealign`) | Apply throughout the manager.                                             | Apply throughout the manager.                                                |

        #### Movement and locked content
        `-nomove` checks only the directly moved leaf. It is not imposed on ancestors. In a swap, both existing flags
        are checked because both contents would move; no flag is added to the destination. Moving another leaf beside
        protected content is allowed, including converting its current leaf position into a split. Moving or wrapping
        an ancestor, changing neighboring panes, and normal geometry changes can change a protected leaf's screen
        position.

        `-nomove` alone does not prevent undocking, docking, deletion, splitting, resizing, or moving a floating window
        on screen. `-noundock` is the separate restriction on leaving the docked tree. It does not prohibit returning
        floating content with [dock][splitlayout.dock], or moving and swapping it while docked. The current public
        [move][splitlayout.move], [swap][splitlayout.swap], and [undock][splitlayout.undock] commands accept leaves,
        not complete split subtrees; movement flags cannot be assigned to split nodes.

        `-locked true` sets both movement flags and protects adjacent placement boundaries. [move][splitlayout.move]
        and [dock][splitlayout.dock], including gestures, reject placing content against the edges selected by
        `-lockedside`. Shared slots check both neighbors: naming the unlocked neighbor with `-before` or `-after`
        cannot bypass the restriction. Sash and outer-rim drop zones use the same validation. Internal ancestor sashes
        check only their direct leaf neighbors: locking the bottom leaf of a vertical middle split does not block the
        outer vertical sashes beside that split. Its own selected edges and adjacent sibling slots remain protected,
        and a directly neighboring locked leaf can still block an internal slot.

        There is one exception: an insertion boundary coinciding with an outer root edge also checks descendants
        touching that edge. For example, a nested bottom leaf blocking `bottom` blocks placement below the whole
        root, or below its containing split when that split reaches the root's bottom edge. Its left/right settings
        do not block internal ancestor sashes. Descendants that do not touch the selected root edge do not restrict
        it. The rule uses the proposed tree after removing a moving source, works before mapping, and applies to
        commands, gestures, outer-rim drops, and remembered docking alike. It never changes stored flags or side lists.

        `-lockedside` is a list of blocked physical edges: `left`, `right`, `top`, and `bottom`. The default is
        `{left right top bottom}`. For example, leave the right edge available so other floating windows can return
        even when this is the only remaining docked leaf. Start with a separate two-pane manager:

        ```tcl
        set manager [splitlayout .locked]
        lassign [$manager split [$manager root]] editor incoming
        set floatingToken [$manager undock $incoming]
        $manager constraints $editor -locked true -lockedside {left top bottom}
        $manager dock $floatingToken -right $editor
        ```

        Both sides of a shared slot are checked against each neighbor's own physical edge: inserting after a leaf
        checks its `right` edge in a horizontal parent and its `bottom` edge in a vertical parent. The opposite
        neighbor's `left` or `top` edge is checked too. Before/after are destination commands, not valid lockedside
        values. Split neighbors are searched for locked descendants only at coincident outer root edges.

        An empty list allows incoming placement on every edge while keeping the locked leaf's movement and undocking
        restrictions. Setting `-lockedside` alone does not enable locking; it can be configured in advance, and it is
        preserved when locking is switched off and on. Queries return a unique list in left/right/top/bottom order.
        The setting belongs to leaf/floating content, follows retained splits and docking, and cannot be set on a split.
        Invalid lists reject the whole update without changing settings or cancelling active gestures.

        Default docking still tries its remembered destination (or the existing fallback); it does not search for an
        unblocked edge. If that destination is blocked, use an explicit open edge such as `dock -right`, or drag to
        that edge (see [dock][splitlayout.dock]). Buttons and native close requests use the same default-destination
        validation as before.

        Locked is stored explicitly. Setting `-nomove true -noundock true` separately does not lock destinations.
        `-locked false` clears locking and both movement flags without changing other restrictions. Clearing either
        movement flag individually also clears locking, leaving the other flag unchanged. Set `-locked` in a separate
        call from `-nomove` or `-noundock`; mixing them in one update remains an error. Existing no-op moves are
        allowed.

        Locking does not block explicit creation through [split][splitlayout.split] or [insert][splitlayout.insert],
        deletion, sash resizing, or ordinary geometry changes. Use `-nodestroy`, `-noresize`, and subtree limits for
        those separate restrictions. The flag follows retained content through splitting and docking just like the
        other leaf flags. A floating locked frame may be docked at an allowed destination; once docked, its adjacent
        boundaries are protected.

        #### Destruction and collapse
        `-nodestroy` on leaf content rejects [remove][splitlayout.remove], [clear][splitlayout.clear], and
        [retain][splitlayout.retain] when they would delete that content, even through an ancestor. It does not prevent
        undocking or splitting with retained content, because the frame survives. Removing an unprotected sibling is
        allowed, including automatic collapse of an unprotected parent that preserves protected content. A split
        explicitly marked `-nodestroy` cannot itself be deleted or collapsed; otherwise its unprotected descendants may
        still be edited or removed while the split survives.

        Ancestor flags are not rewritten. An ancestor can report `-nodestroy false` while a descendant makes its
        removal illegal. Validation considers everything the whole operation would delete before changing any widgets
        or records. Delete buttons obey these restrictions. Native close with `-onclose destroy` leaves protected
        content open; `-onclose dock` attempts normal docking and likewise leaves the window open if the destination
        violates constraints.

        These are manager policies, not an access-control boundary. `$manager destroy`, direct Tcl `destroy`,
        destruction of an actual Tk ancestor, and application shutdown remain possible. Removing an outer manager's
        content also destroys nested managers inside it; their independent policies cannot veto their actual Tk
        ancestor's destruction. Raw Tk commands obtained through [frame][splitlayout.frame],
        [widget][splitlayout.widget], or [panedwindow][splitlayout.panedwindow] can bypass manager policies.

        #### Resize locks
        `-noresize` rejects sash gestures that would change the allocation of a protected node, including ancestor
        sashes. An explicitly locked split can still adjust its own internal sashes if its children are not
        locked. With resize locks present, a sash cannot push neighboring sashes to resize a more distant protected
        pane. Changing constraints cancels active manager gestures and prevents further movement from an already active
        native live sash gesture.

        Changed [ratio][splitlayout.ratio] and [proportions][splitlayout.proportions] settings are conservatively
        rejected if the configured split contains a locked descendant: minimum-size fitting can redistribute space
        beyond the requested panes. Reapplying the identical stored proportions is allowed. A lock on the split itself
        does not prohibit its internal proportion changes. Unrelated subtrees remain resizable.

        This does not freeze an absolute size or enforce `wm resizable`: resizing the application or a floating window,
        changing minimum sizes or decoration, and structural operations such as split, insert, move, swap, and dock may
        resize the content. A floating content flag takes effect on its sash allocation after docking. Use
        [minsize][splitlayout.minsize] for minimum dimensions; the manager must still compress allocations when its
        parent supplies insufficient space.

        #### Leaf counts and depth
        A leaf counts as one and has depth zero. A split containing only leaves has depth one; nesting adds one per
        edge. Thus `-maxdepth 0` prevents splitting that node or converting it into a split by moving or docking
        another leaf at its edge. Counts include all docked descendant leaves, not only immediate children. Floating
        content is excluded. Minimum counts are nonnegative integers; maxima accept nonnegative integers or -1. A
        default layout counts its placeholder as one leaf. A rootless layout has zero leaves and no node
        constraints. All numeric constraint values are limited to 2147483647.

        The complete final layout is checked after planned insertion, source removal, and automatic collapse. Moving
        within one bounded subtree does not temporarily violate its count. Moving between subtrees must satisfy source
        and destination limits and all affected ancestors. Undocking can violate a minimum; docking, splitting, and
        insertion can violate a maximum or depth limit. Reordering flat siblings does not increase depth.

        Automatic collapse cannot evade the old parent's minimum: its surviving replacement subtree is checked against
        that parent's limits before collapse is allowed. Limits belong to structural node identity and are discarded
        when that node expires; they are not transferred to a promoted child. Explicit deletion of an entire
        constrained subtree (including [clear][splitlayout.clear]) removes its limits rather than requiring it to
        remain present. Add `-nodestroy` to protect the node's existence. Surviving ancestors' limits are always
        checked.

        New limits must already be satisfied by the current subtree, and minimum must not exceed a finite
        maximum. Invalid updates leave all settings and active gestures unchanged; no panes are silently removed or
        rearranged to fit.

        #### Ownership, commands, and gesture feedback
        Leaf flags belong to the content frame and follow allowed swaps, moves, and docking transitions. When a leaf is
        split, they follow the child selected by `-keep`; the new empty child has default flags. Split flags and
        subtree limits belong to node identity. Limits assigned to a leaf stay on that identifier when it becomes a
        split. Leaf IDs expire on undocking, so their structural limits are discarded; the floating content retains its
        flags and redocking creates a new node with default limits. Floating queries show default subtree-limit values,
        but setting those limits requires a docked node. Removing content discards its flags.

        Commands reject prohibited operations before allocating widgets, changing IDs, cancelling gestures, or mutating
        the tree. Errors have `-errorcode {SPLITLAYOUT CONSTRAINT option id}` and identify the restriction that blocked
        the action. Identical-node swaps and moves, and already-adjacent moves that make no change, remain
        no-ops. Drop previews suppress invalid destinations and release does nothing there. Header buttons retain their
        action icons, including custom images, and become inactive when their current action is illegal. The same
        image is assigned explicitly to normal and disabled states; ttk still controls button styling. Blocked native
        close requests leave the window open without a background error. Flags are explicit settings, not a cached
        summary of every action that might be prohibited by descendants or ancestor bounds.

        ## Headers, tabs and gestures

        ### Dragging panes
        Enable minimal, manager-owned grips for every leaf with the global `-draghandles` property:
        ```tcl
        splitlayout .docking -draghandles true -opaqueresize false
        pack .docking -fill both -expand 1
        lassign [.docking split [.docking root]] first second

        # The existing content API is unchanged.
        set f [.docking frame $first]
        text $f.editor
        pack $f.editor -fill both -expand 1

        # Hide all grips and reclaim their space, including for leaves created later.
        .docking configure -draghandles false
        ```

        The default is `false`. When enabled, each leaf has a full-width rectangular header containing an optional
        centered title and four default buttons for adding, locking, docking or undocking, and closing panes. The grip
        uses ttk theme colors and a height scaled to Tk's display scaling. Application widgets remain entirely inside
        the frame returned by [frame][splitlayout.frame]; pack and grid configurations there survive toggles and moves.

        The header sits above the content by default. Set `-headeropts {-position bottom}` to put the entire
        drag handle, title and buttons below the content. A per-pane override follows the content when it moves,
        floats or docks. Changing the position preserves the content frame and its children.

        ```tcl
        .docking configure -draghandles true -headeropts {-position bottom}
        .docking header $first -position top
        .docking header $first -position inherit
        ```

        Press the left mouse button on a grip and move at least five pixels (the default `-dockopts -threshold`) to
        start dragging. The strip outside its buttons accepts the press; content widgets retain their own mouse
        bindings. The destination is selected within this megawidget:

        | Drop location                                    | Operation                                                  | Preview                              |
        |--------------------------------------------------|------------------------------------------------------------|--------------------------------------|
        | Another leaf's center                            | Swap the two content frames.                               | Outline of the destination pane.     |
        | Left, right, top, or bottom edge of another leaf | Move beside that leaf using the corresponding edge option. | Narrow band at the chosen edge.      |
        | Outer rim of the megawidget                      | Move outside the entire layout region on that side.        | Full-height or full-width edge band. |
        | A native sash between panes                      | Insert before the child following that sash.               | Insertion line at the sash.          |
        | Source leaf                                      | Cancel.                                                    | No destination highlight.            |
        | Outside the megawidget, on screen                | Undock the leaf into a new window.                         | Floating window outline.             |

        By default, the outermost 12 pixels **inside** the megawidget form an outer drop zone (limited to one eighth of
        its size). This zone takes precedence over sashes and local leaf edges. It allows moving a pane to the far
        right or left of an entire stacked region, or above/below an entire row. A matching root orientation reuses
        that split's first or last position; otherwise a new root split is created. Drop just inside the window: points
        outside the megawidget undock on release.

        Farther inside, sashes take precedence over leaf edge zones. Local edge zones default to up to 24 pixels into a
        pane, limited to one quarter of its width or height; corners choose the nearest normalized edge. The preview is
        blue by default, is temporary, and does not resize or rearrange content during dragging. Release performs one
        [move][splitlayout.move], [swap][splitlayout.swap], [undock][splitlayout.undock], or [dock][splitlayout.dock];
        a completed click on the grip emits `<<SplitlayoutPaneClick>>`. The `-sashpreview` setting controls deferred
        sash resizing only, not this docking preview.

        Escape, loss of grip focus, hiding or resizing panes, moving or hiding the containing window, structural layout
        changes, or disabling `-draghandles` cancels the gesture. The grip temporarily takes keyboard focus and a local
        mouse grab so that release outside the grip and Escape are handled. Cleanup restores the prior focus when still
        owned by the grip and releases only its own grab. A new gesture does not replace an existing grab. Dragging
        into separate splitlayout instances or other applications is not supported; an outside drop creates an owned
        floating window instead.

        With handles enabled, `widget leaf` returns the **pane wrapper**, whereas `frame leaf` always returns the
        application content frame (see [widget][splitlayout.widget], [frame][splitlayout.frame]). `container leaf`
        resolves the wrapper's outer geometry container; `container $contentFrame` resolves the wrapper that packs the
        content (see [container][splitlayout.container]). [node][splitlayout.node] recognizes either
        pathname. [locate][splitlayout.locate] resolves application widgets and manager-owned grips to their current
        leaf. Logical [tree][splitlayout.tree] snapshots expose both `widget` and `frame`; actual
        [widgets][splitlayout.widgets] snapshots also include the wrappers, grip canvases, and any temporary preview
        frames.

        The wrapper and grip stay at their leaf position during a swap; only content frames are exchanged. A move
        preserves the moved leaf and its wrapper, while normal split/collapse rules may replace destination
        wrappers. Disabling handles removes wrappers unless leaf borders still need them; do not cache wrapper or
        grip paths across layout changes. Application content paths remain stable.

        Floating windows also have a full-width internal grip when `-draghandles` is enabled. Drag this grip to move
        the floating window and preview destinations in its owner layout. Drop on an edge, sash, or outer rim to dock
        there. A floating drop in a leaf's center docks to its right (it does not swap or discard that leaf). Its
        untouched sole-root placeholder is filled instead. Release elsewhere keeps the window floating at its new
        position. Escape cancels and restores the starting position. Moving native window decorations only moves the
        window; it does not initiate docking.

        By default each grip shows four monochrome SVG buttons with tooltips.

        | Button | Docked leaf                  | Floating content                                                    |
        |--------|------------------------------|---------------------------------------------------------------------|
        | Plus   | Open the pane placement menu | Disabled                                                            |
        | Lock   | Toggle locking               | Toggle locking                                                      |
        | Arrow  | Undock                       | Dock at the default destination defined by [dock][splitlayout.dock] |
        | Cross  | Apply `-closeaction`         | Apply `-closeaction`                                                |

        The cross performs the configured close action, subject to constraints. It never consults `-onclose`; that
        policy controls only the native floating window close request (including Alt+F4). Buttons accept keyboard focus
        and do not start dragging. The global `-draghandles` property controls both strips, including these buttons. A
        floating strip spans the window width and reserves space using the content labelframe's label-widget area,
        preserving application `pack` and `grid` settings. The manager owns the content frame's label-widget options;
        applications should configure children inside the content frame. Use `-headeropts {-buttonside left}` at
        construction or with `configure` to change the default button side from right to left. Docked and floating
        headers inherit this setting.  The `-titlealign` key controls title alignment independently. Changing alignment
        cancels an active drag without moving content. It is independent of ttk button styling. Button appearance
        follows ttk; the icon foreground follows the theme. Preview styling and hit areas continue to use `-dockopts`
        and its option-database resources.

        A docked header with both layout movement and undocking blocked inherits its normal parent cursor, has no
        drag-area tooltip, and does not take a grab on press. Button tooltips remain available. If either operation
        remains possible, the hover cursor is an open hand; destination constraints still apply to each drop. An
        accepted mouse press immediately closes the hand. Crossing the drag threshold changes it to a closed hand
        holding a small window, which remains visible until release or cancellation, including over invalid
        destinations. Returning the pointer near its starting position does not deactivate the drag. A simple click or
        small motion below the threshold makes no layout change and shows no placement preview. Header buttons always
        use the ordinary arrow cursor, including disabled buttons, rather than inheriting the hand cursor. Floating
        headers remain draggable on the desktop independently of layout movement flags. Cursor feedback does not
        require Tklib tooltip.

        Hand artwork and platform handling are embedded in `splitlayout.tcl`; no additional asset files need
        installation. Windows uses embedded monochrome `.cur` assets; X11 uses embedded XBM source and mask assets;
        macOS uses native `openhand` and `closedhand` cursors, and loads the embedded CUR for active dragging.
        The custom assets share a 32-by-32 canvas and a fixed hotspot, so changing state does not shift the pointer.
        They are original package artwork.

        Files are created lazily in the system temporary directory, shared across managers in the interpreter,
        and removed when the last manager using them is destroyed. No files are written into the installation
        directory. Abrupt process termination may leave temporary files behind. If creation or loading fails,
        hover, pressed, and active dragging fall back to `fleur`, `exchange`, and `icon`, respectively.
        No extra package or C extension is required.

        ### Lock button
        The lock button shows an open padlock while unlocked and a closed padlock while locked. Custom image keys
        describe the next action: `lock` is displayed while unlocked, and `unlock` while locked. A dynamic tooltip
        describes the action and current constraints. The button remains available when movement, undocking, or
        deletion is blocked, so the user can release a lock.  Programmatic constraint changes update its image and
        tooltip. Like the other buttons it supports keyboard activation, never starts a drag, and disappears when
        `-draghandles` is false.

        The lock tooltip reports layout movement and undocking as locked/unlocked from the explicit `-nomove`
        and `-noundock` flags, and lists the docking sides blocked by locking. It shows `none` when locking is off
        or its side list is empty, even if an inactive side list is still stored. For example:

        ```text
        Unlock pane
        Layout movement: locked
        Undocking: locked
        Docking sides blocked by locking: left, top and bottom
        ```

        These are current local restrictions, not predictions of the next click or a summary of every ancestor
        limit. An unlocked movement flag does not override other constraints. Direct constraint updates and button
        clicks refresh the tooltip in docked and floating headers. `-tooltips false` and missing Tklib disable it
        exactly like the other header tooltips; no custom fallback is created.

        `-lockbuttonmode all|outer` is a manager-wide property, accepted at construction and by `configure`, defaulting
        to `all`. It controls only a button click that changes unlocked content to locked content:

        | Mode    | Sides assigned to `-lockedside` when locking   |
        | ------- | ---------------------------------------------- |
        | `all`   | `{left right top bottom}`                      |
        | `outer` | Edges on the immediate parent split's boundary |

        For a horizontal split, every child touches top and bottom; the first child also touches left and the last
        also touches right. For a vertical split, every child touches left and right; the first also touches top and
        the last also touches bottom. Nested leaves use their own immediate parent split, even where that split's
        boundary is internal to the manager. Root leaves and floating content have no parent split and use all sides.

        ```tcl
        $manager configure -draghandles true -lockbuttonmode outer
        ```

        Clicking to lock sets `-locked true` and the computed `-lockedside` together, replacing any previously stored
        side selection. Clicking again uses `-locked false`, clearing both movement flags while retaining the side
        list. Sides are captured at click time: later insertion, collapse, docking, or mode changes do not recompute
        them. To recalculate, unlock and lock again. Changing the mode does not change direct
        [constraints][splitlayout.constraints] semantics, existing flags, or an active drag. The mode belongs to each
        manager independently, including nested managers.

        ### Styling panes and tab controls
        Use ttk styles to give docked and floating panes the same appearance. Define the styles in each theme
        you support. Changing the active theme refreshes existing headers, outlines and built-in SVG icons.
        Content frames keep their paths and application-supplied images keep their colors.

        | Style                          | Options                               | Applies to                                 |
        |--------------------------------|---------------------------------------|--------------------------------------------|
        | `Splitlayout.TFrame`           | `-background`                         | Hull, notebook pages and plain wrappers.   |
        | `SplitlayoutHeader.TLabel`     | `-background`, `-foreground`, `-font` | Header canvas and title.                   |
        | `SplitlayoutHeader.Toolbutton` | `-foreground`                         | Header controls and their built-in icons.  |
        | `SplitlayoutTabAdd.Toolbutton` | `-foreground`                         | Tab add and scroll controls.               |
        | `SplitlayoutLeaf.TFrame`       | `-background`                         | Content frame behind child widgets.        |
        | `SplitlayoutLeaf.TFrame`       | `-bordercolor`, `-focuscolor`         | Leaf border and keyboard focus ring.       |
        | `SplitlayoutStructure.TFrame`  | `-background`, `-bordercolor`         | Split padding and normal outline.          |
        | `SplitlayoutStructure.TFrame`  | `-activecolor`                        | Receiving group outline during docking.    |
        | `SplitlayoutPreview.TFrame`    | `-background`                         | Pane, tab and deferred sash previews.      |
        | `SplitlayoutHeader.TSeparator` | `-background`                         | Flat separator facing the pane content.    |

        The following example configures the current theme. Repeat the settings with a different palette inside
        `ttk::style theme settings` for another theme. Enable the outlines on each manager that needs them.

        ```tcl
        ttk::style configure Splitlayout.TFrame -background #f5f6f7
        ttk::style configure SplitlayoutHeader.TLabel -background #f5f6f7 -foreground #525c6c -font TkDefaultFont
        ttk::style configure SplitlayoutLeaf.TFrame -background #ffffff -bordercolor #cdd3dd -focuscolor #5294e2
        ttk::style configure SplitlayoutPreview.TFrame -background #5294e2
        ttk::style configure SplitlayoutHeader.TSeparator -background #cdd3dd
        ttk::style configure SplitlayoutTabAdd.Toolbutton -foreground #525c6c
        $manager configure -draghandles true -leafopts {-border true -focusoutline true -focuswidth 1}
        ```

        Header icons follow the title foreground unless you set a foreground directly on
        `SplitlayoutHeader.Toolbutton`. The buttons use the active theme's `Toolbutton` layout. The tab add and
        scroll controls share a centered image layout. Their style replaces `SplitlayoutTabAdd.TButton`.
        The hull defaults to `Splitlayout.TFrame`. Its `-style` property can select another frame style.
        Notebook pages use borderless Tk frames with the hull background. This color may be visible briefly
        when switching tabs, before Tk maps the new page's panes. It follows theme and hull style changes.

        Set border, focus and separator colors directly on the named styles above. This keeps a theme's generic
        frame border and background settings from adding lines to every pane. Without these styles the default
        border uses solid relief, the base color is `#909090`, the focus color is `#448aff` and a flat header
        has no separator. Setting `-bordercolor` selects flat relief for the default leaf border.

        Set `-background` directly on `SplitlayoutPreview.TFrame` to color the Add pane outline, move, swap and
        docking previews, the tab insertion marker and the deferred sash marker. Visible previews follow theme
        changes during a gesture. The receiving group outline uses `SplitlayoutStructure.TFrame -activecolor`.

        Without a preview style, pane and tab previews use `#448aff` and deferred sash markers use `#606060`.
        An explicit `-color` in `-dockopts` or `-sashpreviewopts` overrides the corresponding option database
        value, which takes precedence over the style. Set `-color theme` in either dictionary to resume tracking
        the style. Querying the dictionary returns the effective color.

        Per-pane [leaf][splitlayout.leaf] and [header][splitlayout.header] overrides take precedence over manager
        settings, which take precedence over option database values and then theme defaults. Use `inherit` on a
        pane to restore the manager setting. At manager level, set `-leafopts` keys `-background`, `-color`,
        `-focuscolor`, `-relief` or the `-headeropts` key `-separatorcolor` to `theme` to resume tracking the theme.
        Queries return the current effective values.

        ### Content backgrounds
        During a resize, a child widget may briefly expose its content frame. Set `-background` on
        `SplitlayoutLeaf.TFrame` to match the surrounding content. The default follows the manager's hull
        background when the leaf style has no explicit background. Child widgets keep their own colors.

        ```tcl
        ttk::style configure SplitlayoutLeaf.TFrame -background #373737 -bordercolor #696969
        $manager configure -leafopts {-background theme}
        $manager leaf $id -background navy
        $manager leaf $id -background inherit
        ```

        Use [leaf][splitlayout.leaf] for persistent overrides. Theme changes also update hidden panes.
        A floating pane with a border uses the frame itself to draw the border in `-color`. Docking the pane
        or disabling its border reveals the current content background. Changing the background alone
        preserves frame paths, focus and pane geometry.

        ### Leaf outlines
        Use `-leafopts {-border true}` to surround each leaf's header and content with one independent outline.

        The header and content share the same inner left and right edges. Floating windows use the same settings. With
        leaf outlines enabled, the header draws only the separator facing the content, below a top header or above a
        bottom header. `-headeropts -borderwidth` sets its thickness. Zero hides the separator. With flat relief,
        `-separatorcolor` sets the line color even when the leaf outline is off. Other reliefs use Tk's edges. The
        outline remains when `-draghandles false`; `-showstructure` continues to describe split groups separately. No
        application widgets are recreated or reparented. Geometry managers reserve the border's thickness.

        ```tcl
        $manager configure -leafopts {-border true -borderwidth 2 -relief ridge}
        $manager configure -leafopts {-color #808080}
        ```

        `-leafopts -border` defaults to false and `-leafopts -borderwidth` to 1. Use `-relief flat` for an exact
        `-color` border. Zero width hides the line. Raised, sunken, ridge and groove derive shades from the base
        color. Solid relief uses Tk's native solid border. See [Styling panes and tab controls]. Set the option
        database resource `*splitlayoutLeafColor` (class `SplitlayoutLeafColor`) before construction to change the
        default. Dictionary updates are validated atomically and retain unspecified keys.  Changes cancel active
        gestures and preserve content, titles, and logical split proportions.  Floating borders temporarily use the
        content frame's background as their base color; the prior background is restored when the border is disabled or
        the window is docked.

        ### Keyboard focus outline
        Set `-leafopts {-focusoutline true}` to mark the pane that contains keyboard focus. The outline includes the
        header and content area, and works in both docked and floating panes. Each manager follows focus
        independently. Enable it on the inner manager to highlight the focused plot. Enable it on both managers to
        highlight the outer host pane as well. Moving focus to the tab strip or out of the layout clears the highlight.

        Set `-focusonclick true` to give the content frame keyboard focus when a primary click or a completed handle
        click leaves focus outside the pane. A child such as an entry keeps focus if it already has it. With nested
        managers, the innermost enclosing pane with click focus enabled handles the click. Click focus and the outline
        both default to off and can be enabled independently.

        ```tcl
        $manager configure -leafopts {-focusonclick true -focusoutline true -focuscolor #448aff -focuswidth 2}
        $manager leaf $leaf -focuscolor orange
        ```

        The focus outline defaults to off, with a two-pixel width and a theme color. Each enabled pane reserves
        that width on all four edges in addition to its ordinary border. Moving focus changes only the color. A zero
        width hides the ring. Use [leaf][splitlayout.leaf] to override a key for one pane or set it to `inherit` to
        resume following the manager default.

        Use [hasfocus][splitlayout.hasfocus] to query keyboard focus even when both focus options are off. Pass a
        docked leaf ID, a floating token, or a hidden frame. Focus in a nested manager's docked leaf also counts for
        its enclosing host pane. Once that leaf floats in its own window, focus there counts only for the floating
        pane. A hidden pane always returns 0.

        ### Per-content appearance
        `header id` and `leaf id` return effective dictionaries (see [header][splitlayout.header],
        [leaf][splitlayout.leaf]). Their keys match `-headeropts` and `-leafopts`; [header][splitlayout.header] also
        accepts a literal `-title`. Query a single key or update several keys together:

        ```tcl
        set plot [lindex [$manager leaves] 0]
        $manager header $plot -title Transient -titlealign left -buttonside right
        $manager leaf $plot -border true -borderwidth 2 -color orange
        $manager leaf $plot -color inherit
        set alignment [$manager header $plot -titlealign]
        ```

        An explicit key follows its content frame through swap, move, hide/show and undock/dock. Use the docked leaf
        ID, floating token or hidden frame as appropriate. Each inherited key follows later manager changes. The
        title is always literal, including the word `inherit`. An empty title clears it. Resource defaults are read
        only for the manager. The effective settings also determine the reserved header space and required size.

        ### Header appearance and titles
        The title and empty header area accept dragging; the action buttons do not. Header colors and title font follow
        ttk theme defaults. Set the default header relief and thickness in `-headeropts`. Individual panes can override
        both through [header][splitlayout.header].

        ```tcl
        $manager configure -headeropts {-relief ridge -borderwidth 2 -buttonside left}
        set leaf [lindex [$manager leaves] 0]
        $manager header $leaf -title "Waveforms"
        set heading [$manager header $leaf -title]
        $manager header $leaf -title "" ;# Remove the heading.
        ```

        `-headeropts -relief` accepts `flat` (default), `raised`, `sunken`, `ridge`, `groove`, and `solid`.
        `-headeropts -borderwidth` is a nonnegative integer pixel count (default `1`). A zero-width border is invisible.
        With flat relief, set `-separatorcolor` to a Tk color or to an empty string to hide the separator.
        These settings apply to existing docked and floating headers. See [Styling panes and tab controls].

        `header id -title ?text?` accepts a docked leaf ID, floating token, or hidden frame (see
        [header][splitlayout.header]). Titles default to empty and follow their content through swaps, moves,
        retained-content splits, docking, and undocking. They are independent of the native floating title set by
        `undock -title` (see [undock][splitlayout.undock]). Display uses one line, replacing line breaks with spaces
        and shortening long headings with an ellipsis. The getter returns the original text, including a literal
        `inherit`. A setter returns the full header settings dictionary.  Centering reserves equal space at both ends
        for either button alignment, keeping the title clear of buttons.

        ### Renaming a pane
        Set `-panerename true` to double-click the free area of a docked or floating header and edit its title,
        even when the heading is empty. Buttons keep their own actions. Use `editpane $id` to open the editor
        on a visible header (see [editpane][splitlayout.editpane]). Return leaves a rejected title open for
        correction. Focus loss or a click elsewhere accepts a valid title and discards an invalid one. Escape
        or setting `-panerename false` discards the edit. Interactive pane editing defaults to off.
        The [header][splitlayout.header] command remains available in either mode.

        ### Validating titles
        Both options accept a Tcl command prefix, empty by default. The manager appends four arguments and
        calls the prefix at global scope before committing an inline edit or a title setter.

        * `-tabrenamevalcommand` receives `layout page oldTitle newTitle` for [tabtitle][splitlayout.tabtitle].
        * `-panerenamevalcommand` receives `layout id oldTitle newTitle` for [header][splitlayout.header].
          The ID is a docked leaf, floating token or hidden frame. Use [frame][splitlayout.frame] to get the
          associated content frame.

        Return true to accept or false to reject the proposed title. After rejection with Return, the entry
        retains focus and the proposed text. Edit it and press Return again to retry. Escape or clicking away
        discards the rejected text without invoking the validator again. A rejected programmatic setter returns
        the previous title or header dictionary and leaves all options unchanged. Errors and
        non-boolean results raise errors. Validators should inspect the layout without modifying it.
        Initial titles, snapshot restoration and unchanged titles skip validation. Accepted changes send
        `<<SplitlayoutChanged>>` with operation `tabtitle` or `panetitle` (see [Bindings]).

        ### Title alignment and custom button images
        The `-titlealign` header key accepts `left`, `center` (default), or `right`, independently of
        `-buttonside`. Left and right titles use the respective edge of the free header area, with padding. Centered
        titles remain centered in the whole header. All alignments shorten long text to avoid the buttons; the stored
        title remains unchanged.

        ### Choosing which header buttons appear
        `-headeropts -buttons` selects the manager-wide set of visible buttons. The default is `{add lock dock close}`.
        The dock button toggles docking and undocking. The close button uses `-closeaction`, which defaults to
        `destroy`. Use [header][splitlayout.header] to override either setting for one content frame:

        ```tcl
        $manager configure -headeropts {-buttons {lock dock}}
        $manager header $leaf -buttons {dock close} -closeaction hide
        $manager header $leaf -buttons {}           ;# Title and grip only.
        $manager header $leaf -buttons inherit      ;# Use the manager's button selection again.
        ```

        The add button offers each legal edge of the current pane. Set `$manager configure -headeropts {-adddepth 0}`
        to add beside the current pane only. A depth of 1 also offers its parent group, and 2 includes its
        grandparent. The default `{}` includes all enclosing groups up to the page root. Override this for a single
        pane with `$manager header $leaf -adddepth 1`, or use `inherit` to follow the manager
        setting again (see [header][splitlayout.header]).  Highlighting an entry outlines the proposed half of the
        region.  Selecting it inserts an empty leaf. Bind to `<<SplitlayoutChanged>>` to populate its new content frame
        (see [Bindings]). Floating headers and layouts without a permitted placement disable the button.

        An omitted button occupies no space and has no tooltip or keyboard focus. Hiding the dock button still permits
        drag-to-undock or an explicit [undock][splitlayout.undock] command when constraints allow it. A visible button
        is disabled whenever its operation is prohibited. For example, `-nohide` disables a cross configured to hide,
        while `-closeaction none` disables the cross regardless of constraints. Use `inherit` for `-buttons` or
        `-closeaction` to resume following its manager default. Overrides survive hide/show and undock/dock.

        `-buttonimages` accepts `add`, `dock`, `undock`, `delete`, `lock`, and `unlock` for pane headers, and `tabadd`,
        `tabclose`, `tabclosedisabled`, `tabscrollleft`, `tabscrollright`, `tabscrollup` and `tabscrolldown` for the
        notebook. Values are existing Tk image names, not filenames or raw SVG data. PNG and SVG files/data can be
        loaded into Tk photo images first:
        ```tcl
        set undockImage [image create photo -file undock.png]
        set dockImage [image create photo -file dock.svg -format svg]
        $manager configure -headeropts {-titlealign left}\
                -buttonimages [dict create undock $undockImage dock $dockImage]
        $manager configure -buttonimages {delete {}} ;# Use the built-in delete SVG.
        ```

        Overrides apply globally to existing and future docked and floating headers. Partial dictionaries preserve
        other entries; an empty value restores that action's built-in SVG icon. An empty dictionary changes nothing.
        Invalid keys or missing image names reject the whole update. The toggle uses `undock` while docked and `dock`
        while floating. The lock button uses `lock` or `unlock` according to the current constraint state.
        All visible buttons in a leaf header share one square size. The side accommodates the title font, Tk scaling,
        theme requests and both dimensions of each visible button's images, including both toggle states.
        A larger icon can therefore increase the header height and minimum pane width. Hidden buttons take no space.
        Icons retain their native size and colors. Supply appropriately sized icons and retain them while used.
        The manager never deletes supplied images. To delete one, clear/replace its override first. If an image is
        deleted externally, a subsequent refresh falls back to the built-in SVG icon. After changing an image's
        dimensions in place, reapply its override to refresh header sizing. Tk photo images hold rasterized SVG output,
        not editable vector data.

        #### Presenting the Add menu

        The default `-menupostcommand {}` uses Tk's native popup. To use a different presenter, supply a Tcl
        command prefix at creation or with `configure`. The package calls the prefix at global scope as
        `prefix menu rootX rootY -onclose callback`. The coordinates are screen pixels. The presenter may return
        immediately or wait for dismissal. It must run `{*}$callback $menu $reason` once on dismissal, including
        cancellation. The reason is informational. The widget owns the menu and its entries.

        ```tcl
        package require ttkmenu 0.2
        $manager configure -menupostcommand ::ttkmenu::popup
        ```

        This option affects the header Add button in this manager. It does not affect application-owned
        context menus or nested managers. To display placement previews, activate entries on the supplied
        menu and its submenus and generate `<<MenuSelect>>`. Dismissal and posting errors clear the outline.
        The presenter can invoke the chosen entry with `$menu invoke $index`.

        #### Application-specific pane choices
        Set `-addpanechoicescommand` to offer application pane types under each permitted placement. For example,
        choosing **Right of this pane → Waveform graph** inserts the pane and then creates its contents.

        ```tcl
        proc paneChoices {layout source target side} {
            return [list [dict create label {Waveform graph} command [list createView waveform]]\
                            [dict create label {Trace table} command [list createView traces]]]
        }
        proc createView {kind layout leaf frame} {
            switch $kind {
                waveform {
                    pack [canvas $frame.graph] -fill both -expand 1
                }
                traces {
                    pack [ttk::treeview $frame.traces] -fill both -expand 1
                }
            }
        }
        $manager configure -addpanechoicescommand paneChoices
        ```

        When the menu opens, the provider receives the manager, clicked leaf, placement target and side
        (`left`, `right`, `top` or `bottom`). Return an ordered list of dictionaries with `label` and a nonempty
        `command` prefix. Return an empty list to omit that placement. If all lists are empty, no menu opens.
        The provider only describes choices. Dismissing the menu leaves the layout intact.

        Both menu levels preview the placement. Selecting a pane type rechecks the placement, inserts one leaf and
        emits the usual `<<SplitlayoutChanged>>` event with operation `add`. The selected command then receives the
        manager, new leaf and content frame. Both callbacks run at global scope. Use the selected command to populate
        the frame and the event for bookkeeping. If an event binding discards or replaces the new leaf's content,
        the creation command is skipped. A creation error propagates after insertion and leaves the pane in place.
        An empty provider prefix restores the direct placement commands.

        ### Optional tooltips
        `-tooltips true|false` defaults to `true`. When enabled, the manager attempts `package require tooltip` and
        uses [Tklib\
        tooltip](https://core.tcl-lang.org/tklib/doc/trunk/embedded/md/tklib/files/modules/tooltip/tooltip.md) for the
        drag area and action buttons. Drag-area text describes rearranging/undocking or moving/docking, depending on
        whether the content is docked or floating. If the package cannot load, there are no tooltips and no custom
        fallback. Set `-tooltips false` to remove this manager's tooltip registrations. It does not disable
        application tooltips globally or change their delay, font, colors, or fading. Setting it to `true` retries
        loading the optional package. The value returned by `configure -tooltips` is the requested preference, even
        when the package is unavailable.

        ### Tab position
        Set `-tabposition` to `top` (default), `bottom`, `left` or `right` at creation or at runtime. Top and bottom
        strips run from left to right. Side strips stack tabs from top to bottom with horizontal titles by default. The
        + button follows the last label, followed in scroll mode by left/right or up/down arrows.  The + and scroll
        buttons share a square size based on the visible icons and theme requests. Top and bottom strips also
        accommodate the tab height. On side strips, the group stays centered within the tab width even when titles are
        long. Large icons can increase the space reserved for the strip.  An empty layout places + at the start of the
        chosen edge. Changing sides preserves pages and selection.

        With `-tabrotate true`, left titles read bottom to top (90 degrees) and right titles read top to bottom
        (270 degrees). The close icon stays upright at the end of the title. Editing opens a horizontal entry
        over the strip and page. Rotation requires a Tk notebook label supporting `-textangle` and defaults to false.

        On left and right strips, `-tabbuttonorient vertical` (default) stacks +, up and down in a column. Choose
        `horizontal` for a single row below the tabs. The strip widens if needed to fit the row. This setting is
        independent of title rotation. Top and bottom strips always use a horizontal row.

        ```tcl
        $layout configure -tabposition left -taboverflow scroll -tabrotate true -tabbuttonorient vertical
        $layout configure -buttonimages [dict create tabscrollup $upImage tabscrolldown $downImage]
        $layout tabscroll down
        ```

        ### Scrolling tab labels
        The default `-taboverflow compress` lets ttk squeeze horizontal tabs to fit. Tk does not compress tab heights,
        so left and right strips show scroll arrows automatically when the tabs exceed the available height. With
        `-taboverflow scroll`, both orientations always show arrows and labels keep their natural size. The previous
        and next arrow buttons follow the + button. Each scrolls one visible strip length; on a vertical strip they
        move toward earlier or later tabs. Arrows at the ends are disabled.  Hiding + with `-tabaddbutton false` leaves
        the arrows available. Selecting or editing an offscreen tab brings its label into view. Scrolling alone
        preserves the selected page and its content geometry.

        ```tcl
        $layout configure -tabposition top -taboverflow scroll
        $layout configure -buttonimages [dict create tabscrollleft $prevImage tabscrollright $nextImage]
        bind [winfo toplevel $layout] <Alt-Right> [list $layout tabscroll right]
        ```

        ### Visual structure
        Enable outlines for the whole layout to distinguish flat sibling arrangements from nested groups:
        ```tcl
        .layout configure -showstructure true
        # Also accepted at construction:
        splitlayout .outlined -draghandles true -showstructure true
        ```

        By default, each split receives a one-pixel gray outline and two pixels of inner spacing, giving a three-pixel
        inset on each side. The space inside the outline follows the hull background by default. To customize
        it independently, set `-background` on `SplitlayoutStructure.TFrame`. Set `-bordercolor` for the normal
        outline and `-activecolor` for the receiving group during docking. Their fallbacks are `#909090` and
        `#448aff`. See [Styling panes and tab controls].

        ```tcl
        ttk::style configure SplitlayoutStructure.TFrame -background #464646 -bordercolor #292929 -activecolor #63a4e8
        .layout configure -showstructure true -structureopts {-borderwidth 1 -padding 2}
        ```

        Each manager can override these colors with `-structureopts` keys `-background`, `-color` and
        `-activecolor`. Explicit settings take precedence over the option database and the theme. Set any of
        these keys to `theme` to follow the active style again. A theme change repaints existing groups in place
        and keeps the current docking highlight. The native sash uses its standard ttk styles.

        Flat siblings share one enclosing outline; a nested split has an additional inset outline
        around its children. A sole root leaf has no split outline. The setting is independent of drag handles and
        applies to future splits. During docking, the receiving group uses the active outline color alongside the
        destination preview. For a local edge move that creates a new split, the highlighted outline is the current
        enclosing group. Escape, an invalid destination, and release restore the normal outline color.

        Changing `-showstructure` cancels active gestures and rebuilds geometry while retaining content, native
        panedwindows, and split proportions (subject to available pixel space). Disabling it removes the outlines and
        their spacing. Very small panes can still collapse under Tk's normal geometry constraints.

        With this option enabled, `widget split` returns the enclosing outline frame (see
        [widget][splitlayout.widget]). Use `panedwindow split` to obtain the native ttk panedwindow regardless of the
        option value, for example (see [panedwindow][splitlayout.panedwindow]):

        ```tcl
        set split [.outlined root]
        .outlined split $split
        set pw [.outlined panedwindow $split]
        set position [$pw sashpos 0]
        ```

        [node][splitlayout.node] recognizes both paths. `container split` returns the outer geometry container, while
        `container $pw` returns the outline frame that packs the native panedwindow (see
        [container][splitlayout.container]). [tree][splitlayout.tree] includes both `widget` and `panedwindow` for
        splits; [widgets][splitlayout.widgets] exposes the actual geometry containers. Outline frames remain immediate
        Tk children of the hull.

        ## Application integration

        ### Bindings
        Bind to the manager widget. For the virtual events below, `%W` is the manager and `%d` is one Tcl dictionary.
        A successful layout edit sends `<<SplitlayoutChanged>>` after the manager has updated its model. Commands and
        the corresponding header, menu, keyboard and drag actions use the same notification. Queries, rejected edits,
        previews and unchanged selections or placements are silent.

        Bind to `<<SplitlayoutTabScrolled>>` to observe scrolling from either arrow or the
        [tabscroll][splitlayout.tabscroll] command. Its `%d` dictionary contains `direction` and `offset` (pixels from
        the start of the strip). Buttons report `left` or `right` on horizontal strips and `up` or `down` on vertical
        strips. The command reports the supplied direction. Both `left` and `up` scroll backward on any edge, `right`
        and `down` scroll forward.  It fires once when the requested scroll moves the viewport. Automatic reveal or
        clamping during layout updates is silent.

        Every change contains `operation`, `added` and `removed`. Each entry in `added` is a dictionary with
        `leaf` and `frame` keys. The frame is ready to populate in the binding. A split can produce two new leaf IDs,
        but only the child with a newly allocated frame appears here. `removed` lists destroyed content frame paths
        for removing entries from application state. Both lists can be empty. Temporary return slots created when a
        root is moved, hidden or undocked are excluded. The initial root at construction predates the binding.

        | Command or gesture                                                                                | Event       | Value of `operation` | Additional dictionary keys               | Content frame changes                                                                                                                          |
        |---------------------------------------------------------------------------------------------------|-------------|----------------------|------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------|
        | [Add a tab][splitlayout.addtab] (including the default + button)                                  | Changed     | addtab               | page, index, title                       | Adds a new initial pane when allocated. Adopting the plain tree preserves its frames. An empty first tab can discard the unused initial frame. |
        | [Delete a tab][splitlayout.deletetab] or click its close button                                   | Changed     | deletetab            | page, index, title                       | Removes all owned frames on the page, including hidden and floating content.                                                                   |
        | [Reorder tabs][splitlayout.movetab] by command or drag                                            | Changed     | movetab              | page, oldindex, index                    | None.                                                                                                                                          |
        | [Set a tab title][splitlayout.tabtitle] or commit an inline edit                                  | Changed     | tabtitle             | page, oldtitle, title                    | None.                                                                                                                                          |
        | [Set a pane title][splitlayout.header] or commit an inline edit                                   | Changed     | panetitle            | node, frame, oldtitle, title             | None.                                                                                                                                          |
        | [Populate an empty page][splitlayout.addleaf]                                                     | Changed     | addleaf              | page                                     | Adds the root pane.                                                                                                                            |
        | [Split a leaf][splitlayout.split]                                                                 | Changed     | split                | page, node, children                     | Adds one pane.                                                                                                                                 |
        | [Insert beside a node][splitlayout.insert]                                                        | Changed     | insert               | page, target, side                       | Adds one pane.                                                                                                                                 |
        | Choose a header Add placement or an application pane type                                         | Changed     | add                  | page, target, side                       | Adds one pane before invoking the selected creation command.                                                                                   |
        | [Move a leaf][splitlayout.move] by command or drop                                                | Changed     | move                 | oldpage, page, leaf, frame, target, side | None.                                                                                                                                          |
        | [Swap panes][splitlayout.swap] by command or drop                                                 | Changed     | swap                 | pages, leaves, frames                    | None.                                                                                                                                          |
        | [Undock a leaf][splitlayout.undock]                                                               | Changed     | undock               | page, leaf, frame, token                 | None.                                                                                                                                          |
        | [Dock floating content][splitlayout.dock]                                                         | Changed     | dock                 | oldpage, page, leaf, frame, token        | None.                                                                                                                                          |
        | [Hide a leaf or floating pane][splitlayout.hide]                                                  | Changed     | hide                 | page, node, frame                        | None.                                                                                                                                          |
        | [Show hidden content][splitlayout.show]                                                           | Changed     | show                 | oldpage, page, leaf, frame, token        | None.                                                                                                                                          |
        | [Remove a subtree or detached pane][splitlayout.remove]                                           | Changed     | remove               | page, node                               | Removes the subtree or detached frame. Adds a replacement root when required.                                                                  |
        | [Retain a node and remove its siblings][splitlayout.retain]                                       | Changed     | retain               | page, node                               | Removes the discarded sibling subtrees.                                                                                                        |
        | [Clear the active tree][splitlayout.clear]                                                        | Changed     | clear                | page                                     | Removes the tree. Adds a replacement root when required.                                                                                       |
        | Set [ratio][splitlayout.ratio] or [proportions][splitlayout.proportions], or release a moved sash | Changed     | proportions          | page, node, proportions                  | None.                                                                                                                                          |
        | [Restore a saved layout][splitlayout.restore]                                                     | Changed     | restore              | frames, pages                            | Adds docked panes, excluding reserved return slots. Reports the discarded constructor frame, if any.                                           |
        | [Select a different tab][splitlayout.selecttab]                                                   | TabSelected | No operation key     | oldpage, page                            | None.                                                                                                                                          |

        In the table, Changed means `<<SplitlayoutChanged>>` and TabSelected means `<<SplitlayoutTabSelected>>`.
        `page` is a notebook page path or the plain manager path for tree edits. For selection, an empty page path
        denotes the absence of a notebook selection. Adding the first tab or deleting the selected tab can produce
        both events. A custom tab-add command produces the events for the operations it performs.

        Indices are zero-based. For a move, `side` names the destination option without its leading dash and
        `target` identifies its node or page. For a swap, `frames` gives the frames of `leaves` in their original
        order. When docking or showing docked content, `token` is the old floating token or hidden frame
        and `leaf` is the new ID. When showing floating content, `leaf` is empty and `token` is the new
        floating token. Both page fields identify the remembered home page. Only one show event is sent.
        The proportions list follows child order. Sash motion and ordinary window resizes produce no change event.

        ```tcl
        proc layoutChanged {manager change} {
            # The caller populates restored frames from its saved application data.
            if {[dict get $change operation] eq {restore}} {return}
            foreach pane [dict get $change added] {
                set frame [dict get $pane frame]
                pack [ttk::label $frame.label -text [dict get $pane leaf]]
            }
        }
        bind $manager <<SplitlayoutChanged>> {layoutChanged %W %d}
        ```

        #### Pane clicks and header actions
        A completed primary click or a Tk `<<ContextMenu>>` gesture on a pane header or empty content frame sends
        `<<SplitlayoutPaneClick>>` to the manager. Its `%d` dictionary contains these fields:

        | Field        | Value                                                                                              |
        |--------------|----------------------------------------------------------------------------------------------------|
        | gesture      | `primary` or `context`.                                                                            |
        | button       | Tk mouse button number (1 for primary). Empty if a virtual context gesture has no physical button. |
        | area         | `header` for the handle or its title, or `empty` for the empty content frame.                      |
        | id           | Current docked leaf ID or floating token.                                                          |
        | frame        | Content frame pathname, stable across docking and undocking.                                       |
        | rootx, rooty | Screen coordinates suitable for `tk_popup`.                                                        |

        A header works on populated panes too. Header buttons and application widgets handle their own gestures.
        Empty means the frame has no application child widgets or widgets managed inside it by pack, grid or place.
        Floating header widgets are excluded. An empty tab has no pane to receive the gesture.

        Primary clicks fire on release in the same area. Crossing the drag threshold or cancelling a gesture
        suppresses the click. A movement-locked header remains clickable. When migrating an existing context-menu
        binding to `<<SplitlayoutPaneClick>>`, filter on `gesture` to open the menu only for context gestures.

        This example posts a menu whose command calls the application's `addGraph` procedure:
        ```tcl
        proc paneClick {manager context} {
            if {[dict get $context gesture] ne {context}} {
                return
            }
            set menu $manager.paneMenu
            if {![winfo exists $menu]} {
                menu $menu -tearoff 0
            }
            $menu delete 0 end
            $menu add command -label "Add graph" -command [list addGraph [dict get $context frame]]
            tk_popup $menu [dict get $context rootx] [dict get $context rooty]
        }
        bind $manager <<SplitlayoutPaneClick>> {paneClick %W %d}
        ```

        An enabled header button sends `<<SplitlayoutHeaderAction>>` to the manager after its built-in action runs.
        Mouse and keyboard invocation use the same path. Its dictionary contains `id` and `frame` captured before the
        action, plus `button` (add, lock, dock or close) and `action` (addmenu, lock, unlock, dock, undock, hide or
        destroy). After destruction the frame pathname is useful as an application lookup key. Opening the Add menu
        reports addmenu. Choosing a placement reports a separate layout change with operation add.

        Configure `-headeractioncommand` with a command prefix to decide whether an enabled header button proceeds.
        The callback receives the manager and the same dictionary before the action. Return true to allow the default,
        or false to cancel it. To replace the action, perform your own operation and return false. A callback error
        aborts the default and propagates to the invoking command. Cancelled or replaced actions produce no
        `<<SplitlayoutHeaderAction>>`. Direct layout commands and native window close policies work independently.

        ```tcl
        proc confirmClose {manager action} {
            if {[dict get $action action] ne {destroy}} {
                return 1
            }
            return [expr {[tk_messageBox -parent [dict get $action frame] -type okcancel\
                                   -message {Discard this pane?}] eq {ok}}]
        }
        $manager configure -headeractioncommand confirmClose
        ```

        ### Saving and restoring a layout
        [snapshot][splitlayout.snapshot] returns a versioned Tcl dictionary for the entire manager. It stores page
        order and selection, node IDs, child order, orientations, normalized sash proportions, frame minimum sizes,
        constraints and explicit per-frame header and leaf settings. Each hidden or floating pane retains its return
        page, sibling anchors and share. Floating windows also retain their title, geometry, native state and close
        policy. A hidden pane with a saved `window` record stays hidden until [show][splitlayout.show] reopens it.
        Hidden panes in older snapshots without this record default to docked.

        [restore][splitlayout.restore] accepts a manager created with `-empty` or one that still has its unused
        constructor leaf. It creates empty frames and returns a dictionary mapping **saved frame pathnames to new frame
        pathnames**, including hidden and floating content. The caller can restore its own widgets and data using this
        mapping. Node IDs are preserved. Page paths and floating tokens are local to the new manager. Manager-wide
        style, callbacks and application images come from the destination manager. The window manager applies saved
        native geometry and state according to the destination desktop's capabilities.

        ```tcl
        set channel [open layout.dict w]
        try {
            fconfigure $channel -encoding utf-8 -translation lf
            puts -nonewline $channel [$layout snapshot]
        } finally {
            close $channel
        }

        set channel [open layout.dict r]
        try {
            fconfigure $channel -encoding utf-8 -translation lf
            set description [read $channel]
        } finally {
            close $channel
        }
        set restored [::splitlayout::splitlayout .restored -empty]
        set frames [$restored restore $description]
        # plotDescriptions is application data keyed by the original frame pathname.
        dict for {oldFrame plotSpec} $plotDescriptions {
            createPlotView [dict get $frames $oldFrame] $plotSpec
        }
        ```

        Version 1 uses an ordered `pages` list and dictionaries named `nodes` and `panes`. Each pane is `docked`,
        `hidden` or `floating`. The `selected` field is the saved page path, or empty in plain mode. Treat the
        description as data when reading it. After validation and construction, the manager emits one
        `<<SplitlayoutChanged>>` event with operation `restore`. Its `frames` dictionary is the return value, and
        `pages` maps saved page paths to restored page paths (including the hull in plain mode). Bindings that populate
        ordinary new panes should handle `restore` separately if the caller populates the frames itself.

        ## Options

        | Option                                                                   | Default         | Availability        | Meaning                                                                                               |
        |--------------------------------------------------------------------------|-----------------|---------------------|-------------------------------------------------------------------------------------------------------|
        | `-empty`                                                                 | Absent          | Creation only       | Start without a root and allow the initial page to return to zero leaves.                             |
        | `-width`                                                                 | `800`           | Creation, configure | Nonnegative requested hull width in pixels.                                                           |
        | `-height`                                                                | `600`           | Creation, configure | Nonnegative requested hull height in pixels.                                                          |
        | `-opaqueresize`                                                          | `true`          | Creation, configure | Resize pane content continuously while dragging a sash.                                               |
        | `-resizeinterval`                                                        | `0`             | Creation, configure | Minimum milliseconds between live sash updates. Zero disables throttling.                             |
        | `-protectlastpane`                                                       | `false`         | Creation, configure | Keep the last docked pane on each populated page.                                                     |
        | `-sashpreview`                                                           | `window`        | Creation, configure | Deferred preview mode: `window`, `inline`, or `none`.                                                 |
        | `-lockbuttonmode`                                                        | `all`           | Creation, configure | Lock all edges (`all`) or only immediate parent split boundaries (`outer`).                           |
        | `-tabrotate`                                                             | `false`         | Creation, configure | Rotate titles on left and right strips.                                                               |
        | `-tabbuttonorient`                                                       | `vertical`      | Creation, configure | Side-strip + and scroll group orientation: `horizontal` or `vertical`.                                |
        | `-tabposition`                                                           | `top`           | Creation, configure | Tab strip edge: `top`, `bottom`, `left` or `right`.                                                   |
        | `-tabmanagement`                                                         | `native`        | Creation only       | Page management: `native` or `independent`. See [Tab page management].                                |
        | `-taboverflow`                                                           | `compress`      | Creation, configure | Tab overflow policy: compress or scroll.                                                              |
        | `-tabaddbutton`                                                          | `true`          | Creation, configure | Show the add button on the tab strip or in a rootless layout.                                         |
        | `-tabaddcommand`                                                         | Empty prefix    | Creation, configure | Replace the built-in action when the add button is invoked.                                           |
        | `-tabrename`                                                             | `true`          | Creation, configure | Enable interactive tab title editing.                                                                 |
        | `-tabrenamevalcommand`                                                   | `{}`            | Creation, configure | Validate a proposed tab title before committing it.                                                   |
        | `-panerename`                                                            | `false`         | Creation, configure | Enable interactive pane title editing.                                                                |
        | `-panerenamevalcommand`                                                  | `{}`            | Creation, configure | Validate a proposed pane title before committing it.                                                  |
        | `-tabclosebutton`                                                        | `hover`         | Creation, configure | Tab close cross visibility: hover, always or none.                                                    |
        | `-buttonimages`                                                          | Empty values    | Creation, configure | Custom Tk images for pane header and notebook tab buttons.                                            |
        | `-headeropts`                                                            | Option database | Creation, configure | Header position, alignment, buttons, close action, relief, width and separator color.                 |
        | `-leafopts`                                                              | Option database | Creation, configure | Content background, border, focus outline and click focus.                                            |
        | `-tooltips`                                                              | `true`          | Creation, configure | Use Tklib tooltips when available.                                                                    |
        | `-draghandles`                                                           | `false`         | Creation, configure | Show docking grips on all current and future leaves.                                                  |
        | `-showstructure`                                                         | `false`         | Creation, configure | Outline and inset all current and future splits.                                                      |
        | `-addpanechoicescommand`                                                 | Empty prefix    | Creation, configure | Supply application pane choices for each permitted Add menu placement.                                |
        | `-menupostcommand`                                                       | Empty prefix    | Creation, configure | Replace native posting of the header Add menu.                                                        |
        | `-headeractioncommand`                                                   | Empty prefix    | Creation, configure | Command prefix called with the layout and an action dictionary. Return a boolean to allow the action. |
        | `-dockopts`                                                              | Option database | Creation, configure | Docking preview colors, dimensions, detection zones and drag threshold.                               |
        | `-structureopts`                                                         | Option database | Creation, configure | Split outline colors, padding background, width and padding.                                          |
        | `-sashpreviewopts`                                                       | Option database | Creation, configure | Deferred sash preview color and width.                                                                |
        | `-padding`, `-borderwidth`, `-relief`, `-cursor`, `-takefocus`, `-style` | ttk frame       | Configure only      | Delegate to the hull. Query each property for its current value.                                      |
        | `-class`                                                                 | Empty value     | Query only          | Read the hull’s class override.                                                                       |

        The defaults shown apply without option database overrides. Deferred mode affects sash dragging; resizing the
        containing window and programmatic sizing still update the layout normally. Use [minsize][splitlayout.minsize]
        to set content minima and [requiredsize][splitlayout.requiredsize] to query the resulting outer requirement. A
        container smaller than that requirement can compress panes below their minima.

        The class uses `oo::configurable` properties directly, without creating option objects. Query a property with
        `configure -name`. With no arguments, `configure` returns a dictionary of property names and current values,
        rather than Tk-style option descriptors:

        ```tcl
        set preview [.layout configure -sashpreview]
        set properties [.layout configure]
        .layout configure -opaqueresize false -padding 4
        ```

        The hull properties `-width`, `-height`, `-padding`, `-borderwidth`, `-relief`, `-cursor`, `-takefocus`, and
        `-style` delegate to the ttk frame. `-class` is read-only. Splitlayout reads its own resources on the hull
        during construction. Explicit constructor values override database values, including false and empty values.

        Native property setters run in argument order. If a later value is invalid, earlier successful changes remain
        in effect. Invalid resizing values leave that property's value and any active drag unchanged; changing a valid
        resizing value cancels the active drag. Setting the same value preserves it.

        ### Appearance and drag detection
        Manager-owned decoration and drag detection settings follow graphtoolbar's Tk option-database convention:
        package-specific resource names, defaults registered at `widgetDefault` priority, and dictionary properties for
        explicit per-instance overrides. No option instances are created.

        ```tcl
        package require splitlayout

        option add *splitlayoutDockColor orange userDefault
        option add *splitlayoutDockOuterWidth 20 userDefault
        option add *splitlayoutDockEdgeWidth 32 userDefault
        option add *splitlayoutStructureColor gray55 userDefault
        option add *splitlayoutStructureActiveColor orange userDefault

        set styled [::splitlayout::splitlayout .styled -draghandles true -showstructure true -dockopts {-threshold 8}\
                -structureopts {-padding 3}]
        pack $styled -fill both -expand 1

        # Partial updates keep all unspecified settings.
        $styled configure -dockopts {-color purple -outerwidth 24}
        $styled configure -sashpreviewopts {-color gray40 -width 5}
        set docking [$styled configure -dockopts]
        ```

        | Property                 | Key                | Resource name                      | Resource class                     | Default               |
        |--------------------------|--------------------|------------------------------------|------------------------------------|-----------------------|
        | `-buttonimages`          | `add`              | `splitlayoutAddImage`              | `SplitlayoutAddImage`              | Empty                 |
        | `-buttonimages`          | `dock`             | `splitlayoutDockImage`             | `SplitlayoutDockImage`             | Empty                 |
        | `-buttonimages`          | `undock`           | `splitlayoutUndockImage`           | `SplitlayoutUndockImage`           | Empty                 |
        | `-buttonimages`          | `delete`           | `splitlayoutDeleteImage`           | `SplitlayoutDeleteImage`           | Empty                 |
        | `-buttonimages`          | `lock`             | `splitlayoutLockImage`             | `SplitlayoutLockImage`             | Empty                 |
        | `-buttonimages`          | `unlock`           | `splitlayoutUnlockImage`           | `SplitlayoutUnlockImage`           | Empty                 |
        | `-buttonimages`          | `tabadd`           | `splitlayoutTabAddImage`           | `SplitlayoutTabAddImage`           | Empty                 |
        | `-buttonimages`          | `tabclose`         | `splitlayoutTabCloseImage`         | `SplitlayoutTabCloseImage`         | Empty                 |
        | `-buttonimages`          | `tabscrollleft`    | `splitlayoutTabScrollLeftImage`    | `SplitlayoutTabScrollLeftImage`    | Empty                 |
        | `-buttonimages`          | `tabscrollup`      | `splitlayoutTabScrollUpImage`      | `SplitlayoutTabScrollUpImage`      | Empty                 |
        | `-buttonimages`          | `tabscrollright`   | `splitlayoutTabScrollRightImage`   | `SplitlayoutTabScrollRightImage`   | Empty                 |
        | `-buttonimages`          | `tabscrolldown`    | `splitlayoutTabScrollDownImage`    | `SplitlayoutTabScrollDownImage`    | Empty                 |
        | `-buttonimages`          | `tabclosedisabled` | `splitlayoutTabCloseDisabledImage` | `SplitlayoutTabCloseDisabledImage` | Empty                 |
        | `-dockopts`              | `-color`           | `splitlayoutDockColor`             | `SplitlayoutDockColor`             | `theme`               |
        | `-dockopts`              | `-linewidth`       | `splitlayoutDockLineWidth`         | `SplitlayoutDockLineWidth`         | `3`                   |
        | `-dockopts`              | `-edgewidth`       | `splitlayoutDockEdgeWidth`         | `SplitlayoutDockEdgeWidth`         | `24`                  |
        | `-dockopts`              | `-outerwidth`      | `splitlayoutDockOuterWidth`        | `SplitlayoutDockOuterWidth`        | `12`                  |
        | `-dockopts`              | `-threshold`       | `splitlayoutDockThreshold`         | `SplitlayoutDockThreshold`         | `5`                   |
        | `-draghandles`           |                    | `splitlayoutDragHandles`           | `SplitlayoutDragHandles`           | `false`               |
        | `-addpanechoicescommand` |                    | `splitlayoutAddPaneChoicesCommand` | `SplitlayoutAddPaneChoicesCommand` | `{}`                  |
        | `-menupostcommand`       |                    | `splitlayoutMenuPostCommand`       | `SplitlayoutMenuPostCommand`       | `{}`                  |
        | `-headeractioncommand`   |                    | `splitlayoutHeaderActionCommand`   | `SplitlayoutHeaderActionCommand`   | `{}`                  |
        | `-headeropts`            | `-titlealign`      | `splitlayoutHeaderTitleAlign`      | `SplitlayoutHeaderTitleAlign`      | `center`              |
        | `-headeropts`            | `-position`        | `splitlayoutHeaderPosition`        | `SplitlayoutHeaderPosition`        | `top`                 |
        | `-headeropts`            | `-buttonside`      | `splitlayoutHeaderButtonSide`      | `SplitlayoutHeaderButtonSide`      | `right`               |
        | `-headeropts`            | `-relief`          | `splitlayoutHeaderRelief`          | `SplitlayoutHeaderRelief`          | `flat`                |
        | `-headeropts`            | `-borderwidth`     | `splitlayoutHeaderBorderWidth`     | `SplitlayoutHeaderBorderWidth`     | `1`                   |
        | `-headeropts`            | `-separatorcolor`  | `splitlayoutHeaderSeparatorColor`  | `SplitlayoutHeaderSeparatorColor`  | `theme`               |
        | `-headeropts`            | `-buttons`         | `splitlayoutHeaderButtons`         | `SplitlayoutHeaderButtons`         | `add lock dock close` |
        | `-headeropts`            | `-adddepth`        | `splitlayoutHeaderAddDepth`        | `SplitlayoutHeaderAddDepth`        | `{}`                  |
        | `-headeropts`            | `-closeaction`     | `splitlayoutHeaderCloseAction`     | `SplitlayoutHeaderCloseAction`     | `destroy`             |
        | `-height`                |                    | `splitlayoutHeight`                | `SplitlayoutHeight`                | `600`                 |
        | `-leafopts`              | `-background`      | `splitlayoutLeafBackground`        | `SplitlayoutLeafBackground`        | `theme`               |
        | `-leafopts`              | `-border`          | `splitlayoutLeafBorder`            | `SplitlayoutLeafBorder`            | `0`                   |
        | `-leafopts`              | `-borderwidth`     | `splitlayoutLeafBorderWidth`       | `SplitlayoutLeafBorderWidth`       | `1`                   |
        | `-leafopts`              | `-relief`          | `splitlayoutLeafRelief`            | `SplitlayoutLeafRelief`            | `theme`               |
        | `-leafopts`              | `-color`           | `splitlayoutLeafColor`             | `SplitlayoutLeafColor`             | `theme`               |
        | `-leafopts`              | `-focusonclick`    | `splitlayoutLeafFocusOnClick`      | `SplitlayoutLeafFocusOnClick`      | `0`                   |
        | `-leafopts`              | `-focusoutline`    | `splitlayoutLeafFocusOutline`      | `SplitlayoutLeafFocusOutline`      | `0`                   |
        | `-leafopts`              | `-focuscolor`      | `splitlayoutLeafFocusColor`        | `SplitlayoutLeafFocusColor`        | `theme`               |
        | `-leafopts`              | `-focuswidth`      | `splitlayoutLeafFocusWidth`        | `SplitlayoutLeafFocusWidth`        | `2`                   |
        | `-lockbuttonmode`        |                    | `splitlayoutLockButtonMode`        | `SplitlayoutLockButtonMode`        | `all`                 |
        | `-opaqueresize`          |                    | `splitlayoutOpaqueResize`          | `SplitlayoutOpaqueResize`          | `true`                |
        | `-resizeinterval`        |                    | `splitlayoutResizeInterval`        | `SplitlayoutResizeInterval`        | `0`                   |
        | `-protectlastpane`       |                    | `splitlayoutProtectLastPane`       | `SplitlayoutProtectLastPane`       | `false`               |
        | `-sashpreview`           |                    | `splitlayoutSashPreview`           | `SplitlayoutSashPreview`           | `window`              |
        | `-sashpreviewopts`       | `-color`           | `splitlayoutSashPreviewColor`      | `SplitlayoutSashPreviewColor`      | `theme`               |
        | `-sashpreviewopts`       | `-width`           | `splitlayoutSashPreviewWidth`      | `SplitlayoutSashPreviewWidth`      | `3`                   |
        | `-showstructure`         |                    | `splitlayoutShowStructure`         | `SplitlayoutShowStructure`         | `false`               |
        | `-structureopts`         | `-background`      | `splitlayoutStructureBackground`   | `SplitlayoutStructureBackground`   | `theme`               |
        | `-structureopts`         | `-color`           | `splitlayoutStructureColor`        | `SplitlayoutStructureColor`        | `theme`               |
        | `-structureopts`         | `-activecolor`     | `splitlayoutStructureActiveColor`  | `SplitlayoutStructureActiveColor`  | `theme`               |
        | `-structureopts`         | `-borderwidth`     | `splitlayoutStructureBorderWidth`  | `SplitlayoutStructureBorderWidth`  | `1`                   |
        | `-structureopts`         | `-padding`         | `splitlayoutStructurePadding`      | `SplitlayoutStructurePadding`      | `2`                   |
        | `-tabaddbutton`          |                    | `splitlayoutTabAddButton`          | `SplitlayoutTabAddButton`          | `true`                |
        | `-tabaddcommand`         |                    | `splitlayoutTabAddCommand`         | `SplitlayoutTabAddCommand`         | `{}`                  |
        | `-tabbuttonorient`       |                    | `splitlayoutTabButtonOrient`       | `SplitlayoutTabButtonOrient`       | `vertical`            |
        | `-tabclosebutton`        |                    | `splitlayoutTabCloseButton`        | `SplitlayoutTabCloseButton`        | `hover`               |
        | `-tabmanagement`         |                    | `splitlayoutTabManagement`         | `SplitlayoutTabManagement`         | `native`              |
        | `-taboverflow`           |                    | `splitlayoutTabOverflow`           | `SplitlayoutTabOverflow`           | `compress`            |
        | `-tabposition`           |                    | `splitlayoutTabPosition`           | `SplitlayoutTabPosition`           | `top`                 |
        | `-tabrename`             |                    | `splitlayoutTabRename`             | `SplitlayoutTabRename`             | `true`                |
        | `-tabrenamevalcommand`   |                    | `splitlayoutTabRenameValCommand`   | `SplitlayoutTabRenameValCommand`   | `{}`                  |
        | `-panerename`            |                    | `splitlayoutPaneRename`            | `SplitlayoutPaneRename`            | `false`               |
        | `-panerenamevalcommand`  |                    | `splitlayoutPaneRenameValCommand`  | `SplitlayoutPaneRenameValCommand`  | `{}`                  |
        | `-tabrotate`             |                    | `splitlayoutTabRotate`             | `SplitlayoutTabRotate`             | `false`               |
        | `-tooltips`              |                    | `splitlayoutTooltips`              | `SplitlayoutTooltips`              | `true`                |
        | `-width`                 |                    | `splitlayoutWidth`                 | `SplitlayoutWidth`                 | `800`                 |

        The database is queried against the layout hull once during construction. Standard Tk name/class patterns and
        priorities apply; for example, `*editor.layout.splitlayoutDockColor` scopes a resource to a layout below
        `.editor`. Explicit constructor dictionary keys override database values. Later database changes affect newly
        created layouts only; use `configure` for an existing layout. Built-in defaults are still available if the
        application calls `option clear`. The appearance dictionaries are accepted both at construction and by
        `configure`; an empty dictionary leaves current settings unchanged.

        All dimensions are integer **screen pixels**, from zero to 2147483647, without additional DPI scaling. Colors
        must be valid Tk colors unless the key accepts `theme`. Preview line widths (`-dockopts -linewidth` and
        `-sashpreviewopts -width`) must be at least one.

        - `-dockopts -color` controls pane and tab previews. Both this color and `-sashpreviewopts -color` accept
        `theme` as described in [Styling panes and tab controls]. `-linewidth` controls the center-swap outline and
        sash insertion line; edge-preview bands use the corresponding detection width. Preview strokes are clipped to
        the region.
        - `-outerwidth` specifies the band inside the hull for docking beside the entire layout, capped at one eighth
        of each hull dimension. Zero disables outer docking zones.
        - `-edgewidth` specifies each leaf's local edge band, capped at one quarter of each leaf dimension. Zero
        disables local edge moves, allowing center swaps there instead. Native sash and outer-zone precedence remain
        unchanged.
        - `-threshold` specifies the minimum movement along either screen axis before a grip drag activates. Zero
        activates on the first motion event. A press and release on the grip without motion emits
        `<<SplitlayoutPaneClick>>`.
        - `-structureopts` controls the outline colors, padding background, border thickness and inner spacing.
        The inset per side is `-borderwidth + -padding`. A zero border width hides the outline; padding can also be
        zero.
        - `-sashpreviewopts` controls the manager's deferred-resize marker in both `window` and `inline` modes; `none`
        remains invisible.

        Dictionary updates validate all supplied values before changing anything. An invalid key, color, or distance
        leaves that dictionary and any active gesture intact. Successful changes cancel active gestures; unchanged
        assignments do nothing. Structure changes rebuild geometry while retaining content and proportions. Each
        dictionary update is atomic; separate property/value pairs retain the usual ordered `oo::configurable`
        behavior.

        The scalar properties in the table also read the option database at construction. For example,
        `*splitlayoutDragHandles` controls the initial visibility of the headers. The ttk theme controls native
        sash appearance and hit areas.
    }

    # Names are package-specific; native ttk resources and styles are untouched.
    variable managerResources {
        opaqueresize {splitlayoutOpaqueResize true}
        resizeinterval {splitlayoutResizeInterval 0}
        protectlastpane {splitlayoutProtectLastPane false}
        sashpreview {splitlayoutSashPreview window}
        draghandles {splitlayoutDragHandles false}
        showstructure {splitlayoutShowStructure false}
        lockbuttonmode {splitlayoutLockButtonMode all}
        tabrotate {splitlayoutTabRotate false}
        tabbuttonorient {splitlayoutTabButtonOrient vertical}
        tabposition {splitlayoutTabPosition top}
        tabmanagement {splitlayoutTabManagement native}
        taboverflow {splitlayoutTabOverflow compress}
        tabaddbutton {splitlayoutTabAddButton true}
        addpanechoicescommand {splitlayoutAddPaneChoicesCommand {}}
        menupostcommand {splitlayoutMenuPostCommand {}}
        headeractioncommand {splitlayoutHeaderActionCommand {}}
        tabaddcommand {splitlayoutTabAddCommand {}}
        tabrenamevalcommand {splitlayoutTabRenameValCommand {}}
        panerename {splitlayoutPaneRename false}
        panerenamevalcommand {splitlayoutPaneRenameValCommand {}}
        tabrename {splitlayoutTabRename true}
        tabclosebutton {splitlayoutTabCloseButton hover}
        tooltips {splitlayoutTooltips true}
        width {splitlayoutWidth 800}
        height {splitlayoutHeight 600}
    }
    dict for {key spec} $managerResources {
        option add *[lindex $spec 0] [lindex $spec 1] widgetDefault
    }
    variable appearanceResources {
        buttonimages {
            add {splitlayoutAddImage image {}}
            dock {splitlayoutDockImage image {}}
            undock {splitlayoutUndockImage image {}}
            delete {splitlayoutDeleteImage image {}}
            lock {splitlayoutLockImage image {}}
            unlock {splitlayoutUnlockImage image {}}
            tabadd {splitlayoutTabAddImage image {}}
            tabclose {splitlayoutTabCloseImage image {}}
            tabscrollleft {splitlayoutTabScrollLeftImage image {}}
            tabscrollup {splitlayoutTabScrollUpImage image {}}
            tabscrollright {splitlayoutTabScrollRightImage image {}}
            tabscrolldown {splitlayoutTabScrollDownImage image {}}
            tabclosedisabled {splitlayoutTabCloseDisabledImage image {}}
        }
        dockopts {
            -color {splitlayoutDockColor color theme}
            -linewidth {splitlayoutDockLineWidth positive 3}
            -edgewidth {splitlayoutDockEdgeWidth nonnegative 24}
            -outerwidth {splitlayoutDockOuterWidth nonnegative 12}
            -threshold {splitlayoutDockThreshold nonnegative 5}
        }
        structureopts {
            -background {splitlayoutStructureBackground color theme}
            -color {splitlayoutStructureColor color theme}
            -activecolor {splitlayoutStructureActiveColor color theme}
            -borderwidth {splitlayoutStructureBorderWidth nonnegative 1}
            -padding {splitlayoutStructurePadding nonnegative 2}
        }
        headeropts {
            -titlealign {splitlayoutHeaderTitleAlign enum center {left center right}}
            -position {splitlayoutHeaderPosition enum top {top bottom}}
            -buttonside {splitlayoutHeaderButtonSide enum right {left right}}
            -relief {splitlayoutHeaderRelief enum flat {flat raised sunken ridge groove solid}}
            -borderwidth {splitlayoutHeaderBorderWidth nonnegative 1}
            -separatorcolor {splitlayoutHeaderSeparatorColor optionalcolor theme}
            -buttons {splitlayoutHeaderButtons buttons {add lock dock close}}
            -adddepth {splitlayoutHeaderAddDepth depth {}}
            -closeaction {splitlayoutHeaderCloseAction enum destroy {destroy hide none}}
        }
        leafopts {
            -background {splitlayoutLeafBackground color theme}
            -border {splitlayoutLeafBorder boolean 0}
            -borderwidth {splitlayoutLeafBorderWidth nonnegative 1}
            -relief {splitlayoutLeafRelief enum theme {flat raised sunken ridge groove solid}}
            -focusonclick {splitlayoutLeafFocusOnClick boolean 0}
            -focusoutline {splitlayoutLeafFocusOutline boolean 0}
            -focuscolor {splitlayoutLeafFocusColor color theme}
            -focuswidth {splitlayoutLeafFocusWidth nonnegative 2}
            -color {splitlayoutLeafColor color theme}
        }
        sashpreviewopts {
            -color {splitlayoutSashPreviewColor color theme}
            -width {splitlayoutSashPreviewWidth positive 3}
        }
    }
    dict for {group entries} $appearanceResources {
        dict for {key spec} $entries {
            option add *[lindex $spec 0] [lindex $spec 2] widgetDefault
        }
    }
    unset group entries key spec
}

proc ::splitlayout::CreationArguments {} {
    # Supplies the constructor argument definitions, shared by creation and side-effect-free help.
    # Returns: An argparse definition list with per-argument descriptions.
    return {
        {path -help {New non-root Tk widget pathname}}
        {-empty -boolean -help {Start without a root leaf and allow the initial layout to return to zero leaves}}
        {-dockopts= -default {} -help {Drag preview colors, line width, detection areas, and activation threshold}}
        {-structureopts= -default {} -help {Split outline colors, padding background, border width and spacing}}
        {-headeropts= -default {} -help {Header placement, relief, width, separator color, buttons and close action}}
        {-leafopts= -default {} -help {Content background, border, focus outline and click focus}}
        {-sashpreviewopts= -default {} -help {Deferred sash preview color and width}}
        {-width= -type integer -help {Nonnegative requested hull width in pixels}}
        {-height= -type integer -help {Nonnegative requested hull height in pixels}}
        {-showstructure= -type boolean -help {Show outlines around split nodes}}
        {-draghandles= -type boolean -help {Show draggable headers and action buttons}}
        {-lockbuttonmode= -enum {all outer}\
                -help {Lock all edges or only edges touching the immediate parent split boundary}}
        {-tabrotate= -type boolean -help {Rotate left and right tab titles to follow the strip}}
        {-tabbuttonorient= -enum {horizontal vertical} -help {Arrange side-strip buttons in a row or column}}
        {-tabposition= -enum {top bottom left right} -help {Place tabs and controls along this edge}}
        {-tabmanagement= -enum {native independent} -help {Choose native or independent tab page management}}
        {-taboverflow= -enum {compress scroll} -help {Compress tab labels or scroll the strip at natural width}}
        {-tabaddbutton= -type boolean -help {Show the notebook add button}}
        {-menupostcommand= -help {Add menu presenter receiving menu rootX rootY -onclose callback}}
        {-addpanechoicescommand= -help {Command prefix receiving the layout, source leaf, target and side;\
                                             return pane choices as label/command dictionaries}}
        {-headeractioncommand= -help {Command prefix receiving the layout and header action dictionary; return a\
                                              boolean to allow the action}}
        {-tabaddcommand= -help {Command prefix to invoke with the layout when adding a tab}}
        {-tabrenamevalcommand= -help {Validate a proposed tab title before committing it.}}
        {-panerename= -type boolean -help {Enable interactive pane title editing.}}
        {-panerenamevalcommand= -help {Validate a proposed pane title before committing it.}}
        {-tabrename= -type boolean -help {Enable interactive tab renaming}}
        {-tabclosebutton= -enum {hover always none} -help {Visibility of notebook tab close buttons}}
        {-buttonimages= -default {} -help {Application-owned images for add, dock, undock, delete, lock, unlock,\
                                                   tabadd, tabclose, tabclosedisabled, tabscrollleft, tabscrollright,\
                                                   tabscrollup and tabscrolldown}}
        {-tooltips= -type boolean -help {Enable header and button tooltips when Tklib tooltip is available}}
        {-opaqueresize= -type boolean -help {Resize panes continuously while moving a sash}}
        {-resizeinterval= -type integer -help {Minimum milliseconds between live sash updates, or 0 for unrestricted}}
        {-protectlastpane= -type boolean -help {Keep the last docked pane on each populated page}}
        {-sashpreview= -enum {window inline none} -help {Preview style when opaque resizing is disabled}}
    }
}

proc ::splitlayout::CreationHelp {args} {
    # Prints creation help without allocating an object or a Tk window.
    #  args - Constructor arguments including -help; other arguments are ignored by argparse help.
    # Returns: Nothing. The normal argparse help completion returns from this procedure.
    argparse -pfirst -help {Create a splitlayout widget, optionally starting without a root} [CreationArguments]
}

oo::configurable create ::splitlayout::splitlayout {
    variable TabRenameValCommand PaneRename PaneRenameValCommand EditEntry EditFrame RejectedTitle CheckingTitle
    variable MenuPostCommand AddMenuSerial AddMenuPosts
    variable ResizeInterval TabProbe GripLayout TabManagement
    variable W Hull Nodes Roots AllowEmptyPages InitialLeaf Book EditTab LastSelected EditOwner TabRename TabAddButton\
            TabRotate TabButtonOrient TabPosition TabOverflow TabOffset TabRowHeight RevealTab HeaderActionCommand\
            AddPaneChoicesCommand PanePress TabAddCommand TabAddIdle TabOrder TabCloseButton TabCloseImages\
            TabCloseSpecs DirtyTabClose Serial Pending Tag Closing Owned Opaque Drag Preview Owner Handles Panels Dock\
            Structure Borders Settings Hidden Floating Vacancies Icons LockButtonMode Tooltips TooltipReady Headers\
            LeafOptions HeaderOptions HeaderRefresh DirtyHeaders Minimums NodeRules ContentRules LivePress ProtectLastPane
    classmethod _ruffClassHook {} {
        # Supplies class and property documentation to Ruff.
        #
        # Returns: Ruff class metadata dictionary.
        return {
            preamble {
                Configurable TclOO layout manager for Tcl/Tk 9.

                `configure` is inherited from `oo::configurable`. With no arguments it returns a dictionary of property
                names and values; with one property name it returns that value. Set properties with option/value
                pairs. Pairs are applied in order, and a failed setter leaves earlier successful assignments in
                effect. Use `configure -name` instead of `cget -name`.

                Hull properties delegate directly to the ttk frame. Layout behavior properties use oo::configurable
                directly, without option objects. Appearance dictionaries take their initial values from the Tk option
                database; see the namespace resource reference.
            }
            propertydescriptions {
                -opaqueresize {
                    Boolean enabling live sash resizing; default `true`. Values are normalized to `0` or `1`.
                    Changing the value cancels an active deferred drag without committing its target.
                }
                -resizeinterval {
                    Minimum delay in milliseconds between live sash updates, from `0` to `2147483647`.
                    The default `0` allows unrestricted movement. Deferred resizing ignores this value. See [Resizing].
                }
                -protectlastpane {
                    Boolean protecting the last docked pane on each page; default `false`. Changing the value
                    updates header actions immediately. See [Protecting the last docked pane].
                }
                -sashpreview {
                    Deferred sash preview: `window`, `inline`, or `none`; default `window`.
                    Changing the value cancels an active deferred drag. Invalid values preserve the old value.
                }
                -draghandles {
                    Boolean enabling manager-owned rectangular headers for every leaf; default `false`. Drag a grip to
                    swap at a leaf center, move at an edge, or insert at a sash. Escape cancels; an outside drop
                    undocks. Floating grips move and dock owned content. Disabling removes docked and floating grips
                    without destroying content. This setting is independent of `-opaqueresize` and applies to future
                    leaves as well.
                }
                -lockbuttonmode {
                    Lock-button policy: `all` or `outer`; default `all`. All blocks all four edges. Outer computes edges
                    on the immediate parent split boundary when clicked. Root leaves and floating content use all
                    four edges. Changing the mode does not rewrite existing constraints or affect direct commands.
                }
                -tabrotate {
                    Rotate left titles 90 degrees and right titles 270 degrees. Default `false`.
                }
                -tabbuttonorient {
                    Layout of the + and scroll buttons on side strips, `vertical` (default) or `horizontal`.
                }
                -tabposition {
                    Notebook edge for tabs and controls. Accepts `top` (default), `bottom`, `left` or `right`.
                }
                -tabmanagement {
                    Read-only after creation. Defaults to `native`. See [Tab page management].
                }
                -taboverflow {
                    Tab strip overflow policy: `compress` (default) or `scroll`.
                }
                -tabaddbutton {
                    Show the notebook add button; default `true`.
                }
                -menupostcommand {
                    Presenter for the header Add menu. An empty prefix uses `tk_popup`. See [Presenting the Add menu].
                }
                -addpanechoicescommand {
                    Command prefix supplying pane choices for each permitted Add menu placement. An empty prefix
                    selects an empty pane directly. See [Application-specific pane choices].
                }
                -headeractioncommand {
                    Command prefix called before an enabled header button acts. See [Bindings].
                }
                -tabaddcommand {
                    Override the built-in add action with a command prefix receiving the layout pathname.
                }
                -tabrenamevalcommand {
                    Validate a proposed tab title before committing it. See [Validating titles].
                }
                -panerename {
                    Enable interactive pane title editing. See [Validating titles].
                }
                -panerenamevalcommand {
                    Validate a proposed pane title before committing it. See [Validating titles].
                }
                -tabrename {
                    Enable interactive tab title editing; default `true`.
                }
                -tabclosebutton {
                    Notebook tab close cross visibility: `hover` (default), `always`, or `none`.
                }
                -buttonimages {
                    Dictionary mapping `add`, `dock`, `undock`, `delete`, `lock`, `unlock`, `tabadd`, `tabclose`,
                    `tabclosedisabled`, `tabscrollleft`, `tabscrollright`, `tabscrollup` and `tabscrolldown` to Tk
                    images. Empty values select built-in SVG icons and are the default. Updates merge atomically; an
                    empty value restores one default. Supplied images are application-owned. Leaf header buttons share
                    one square size in each header. Tab add and scroll buttons share a square size on their
                    strip. Changing images cancels an active drag. Empty dictionaries leave existing overrides
                    unchanged.
                }
                -headeropts {
                    Manager header defaults: `-position` (`top` or `bottom`), `-titlealign`, `-buttonside`, `-relief`,
                    `-borderwidth`, `-separatorcolor`, `-buttons`, `-adddepth` and `-closeaction`.
                    Partial updates retain other keys. See [Styling panes and tab controls].
                }
                -leafopts {
                    Set the content frame color with `-background` (see [Content backgrounds]).
                    Leaf outline `-border`, `-borderwidth`, `-relief` and `-color`. Outlines default to off with
                    a one-pixel width. See [Styling panes and tab controls] for color and relief defaults.
                    Configure the keyboard focus ring with `-focusoutline`, `-focuscolor` and `-focuswidth`
                    and enable click focus with `-focusonclick` (see [Keyboard focus outline]). Changes update docked and
                    floating leaves.
                }
                -tooltips {
                    Boolean enabling drag-area and header-button tooltips when the optional Tklib tooltip package
                    loads; default `true`. Missing packages are silently tolerated. This property expresses the
                    preference, not package availability. Only this manager's registrations are changed; Tklib's
                    global settings remain application-controlled.
                }
                -showstructure {
                    Boolean showing an outline and inset around every split; default `false`. Appearance is set by
                    `-structureopts`. Applies to existing and future splits. Changing it cancels active gestures,
                    preserves content, and rebuilds geometry. During docking the receiving split outline is
                    highlighted.
                }
                -dockopts {
                    Dictionary of docking preview and detection settings: `-color`, `-linewidth`, `-edgewidth`,
                    `-outerwidth`, and `-threshold`. Defaults come from the Tk option database. Partial updates retain
                    other keys. Set `-color theme` to follow `SplitlayoutPreview.TFrame -background`.
                }
                -structureopts {
                    The `-background` key colors the padding. The `-color` and `-activecolor` keys control the
                    normal and receiving outlines. Set any color to `theme` to track the current style.
                    The `-borderwidth` and `-padding` keys set pixel distances. Partial updates retain other keys.
                }
                -sashpreviewopts {
                    Dictionary of deferred sash preview settings: `-color` and `-width`. Applies to window and inline
                    preview modes. Defaults come from the Tk option database. Partial updates retain other keys.
                    Set `-color theme` to follow `SplitlayoutPreview.TFrame -background`.
                }
                -width {
                    Requested hull width, delegated to the ttk frame; constructor default `800`.
                }
                -height {
                    Requested hull height, delegated to the ttk frame; constructor default `600`.
                }
                -padding {
                    Internal hull padding, delegated to the ttk frame.
                }
                -borderwidth {
                    Hull border width, delegated to the ttk frame.
                }
                -relief {
                    Hull relief, delegated to the ttk frame.
                }
                -cursor {
                    Hull cursor, delegated to the ttk frame.
                }
                -takefocus {
                    Hull focus traversal setting, delegated to the ttk frame.
                }
                -style {
                    Hull ttk style, delegated to the ttk frame.
                }
                -class {
                    Read-only hull class override; empty when the default ttk class is used.
                }
            }
        }
    }
    property opaqueresize -get {
        return $Opaque
    } -set {
        if {![string is boolean -strict $value]} {
            return -code error "expected boolean value but got '$value'"
        }
        set value [expr {!!$value}]
        if {![info exists Opaque] || ($value != $Opaque)} {
            my CancelDrag
            set Opaque $value
        }
    }
    property resizeinterval -get {
        return $ResizeInterval
    } -set {
        if {![string is entier -strict $value] || ($value < 0) || ($value > 2147483647)} {
            return -code error {-resizeinterval requires an integer from 0 to 2147483647}
        }
        if {![info exists ResizeInterval] || ($value != $ResizeInterval)} {
            if {$Opaque && (($Drag ne {}) || ($LivePress ne {}))} {
                my CancelDrag
            }
            set ResizeInterval [expr {int($value)}]
        }
    }
    property protectlastpane -get {
        return $ProtectLastPane
    } -set {
        if {![string is boolean -strict $value]} {
            return -code error "expected boolean value but got '$value'"
        }
        set value [expr {!!$value}]
        if {![info exists ProtectLastPane] || ($value != $ProtectLastPane)} {
            my CancelDrag
            set ProtectLastPane $value
            if {[dict size $Headers]} {
                my RefreshHeaders
            }
        }
    }
    property sashpreview -get {
        return $Preview
    } -set {
        if {$value ni {window inline none}} {
            return -code error {expected -sashpreview window, inline, or none}
        }
        if {![info exists Preview] || ($value ne $Preview)} {
            my CancelDrag
            set Preview $value
        }
    }
    property draghandles -get {
        return $Handles
    } -set {
        if {![string is boolean -strict $value]} {
            return -code error "expected boolean value but got '$value'"
        }
        set value [expr {!!$value}]
        if {![info exists Handles] || ($value != $Handles)} {
            my CancelDrag
            set Handles $value
            if {[dict size $Roots]} {
                my CaptureAll
                my Rebuild
            }
        }
    }
    property lockbuttonmode -get {
        return $LockButtonMode
    } -set {
        if {$value ni {all outer}} {
            return -code error {expected lockbuttonmode all or outer}
        }
        set LockButtonMode $value
    }
    property tabrotate -get {
        return $TabRotate
    } -set {
        if {![string is boolean -strict $value]} {
            return -code error {expected boolean -tabrotate}
        }
        if {$value && ({-textangle} ni [ttk::style element options Notebook.label])} {
            return -code error {tab rotation requires Tk support for -textangle}
        }
        set value [expr {!!$value}]
        if {[info exists TabRotate] && ($TabRotate == $value)} {
            return
        }
        set TabRotate $value
        my RefreshTabStrip
    }
    property tabbuttonorient -get {
        return $TabButtonOrient
    } -set {
        if {$value ni {horizontal vertical}} {
            return -code error {expected -tabbuttonorient horizontal or vertical}
        }
        if {[info exists TabButtonOrient] && ($TabButtonOrient eq $value)} {
            return
        }
        set TabButtonOrient $value
        my RefreshTabStrip
    }
    property tabposition -get {
        return $TabPosition
    } -set {
        if {$value ni {top bottom left right}} {
            return -code error {expected -tabposition top, bottom, left or right}
        }
        if {[info exists TabPosition] && ($TabPosition eq $value)} {
            return
        }
        set TabPosition $value
        my RefreshTabStrip
    }
    property tabmanagement -kind readable -get {
        return $TabManagement
    }
    property taboverflow -get {
        return $TabOverflow
    } -set {
        if {$value ni {compress scroll}} {
            return -code error {expected -taboverflow compress or scroll}
        }
        if {[info exists TabOverflow] && ($TabOverflow eq $value)} {
            return
        }
        set TabOverflow $value
        my RefreshTabStrip
    }
    property tabaddbutton -get {
        return $TabAddButton
    } -set {
        if {![string is boolean -strict $value]} {
            return -code error "expected boolean value but got '$value'"
        }
        set TabAddButton [expr {!!$value}]
        if {[dict size $Roots]} {
            my SyncTabClose
            my ScheduleTabAdd
        }
    }
    property menupostcommand -get {
        return $MenuPostCommand
    } -set {
        llength $value
        set MenuPostCommand $value
    }
    property addpanechoicescommand -get {
        return $AddPaneChoicesCommand
    } -set {
        llength $value
        set AddPaneChoicesCommand $value
    }
    property headeractioncommand -get {
        return $HeaderActionCommand
    } -set {
        llength $value
        set HeaderActionCommand $value
    }
    property tabaddcommand -get {
        return $TabAddCommand
    } -set {
        llength $value
        set TabAddCommand $value
    }
    property tabrenamevalcommand -get {
        return $TabRenameValCommand
    } -set {
        llength $value
        set TabRenameValCommand $value
    }
    property panerenamevalcommand -get {
        return $PaneRenameValCommand
    } -set {
        llength $value
        set PaneRenameValCommand $value
    }
    property panerename -get {
        return $PaneRename
    } -set {
        if {![string is boolean -strict $value]} {
            return -code error "expected boolean value but got '$value'"
        }
        set PaneRename [expr {!!$value}]
        if {!$PaneRename && ($EditFrame ne {})} {
            my FinishTitleEdit 0
        }
    }
    property tabrename -get {
        return $TabRename
    } -set {
        if {![string is boolean -strict $value]} {
            return -code error "expected boolean value but got '$value'"
        }
        set TabRename [expr {!!$value}]
        if {!$TabRename} {
            my FinishTabEdit 0
        }
    }
    property tabclosebutton -get {
        return $TabCloseButton
    } -set {
        if {$value ni {hover always none}} {
            return -code error {expected tabclosebutton hover, always or none}
        }
        if {![info exists TabCloseButton] || ($TabCloseButton ne $value)} {
            my CancelTabOrder
            set TabCloseButton $value
            my SyncTabClose
        }
    }
    property buttonimages -get {
        return [dict get $Settings buttonimages]
    } -set {
        my SetAppearance buttonimages $value
    }
    property headeropts -get {
        return [my AppearanceDefaults headeropts]
    } -set {
        my SetAppearance headeropts $value
    }
    property leafopts -get {
        return [my AppearanceDefaults leafopts]
    } -set {
        my SetAppearance leafopts $value
    }
    property tooltips -get {
        return $Tooltips
    } -set {
        if {![string is boolean -strict $value]} {
            return -code error {tooltips must be boolean}
        }
        set Tooltips [expr {!!$value}]
        if {$Tooltips} {
            set TooltipReady [expr {![catch {package require tooltip}]}]
        }
        if {[dict size $Roots]} {
            my SyncHeaderTips
        }
    }
    property showstructure -get {
        return $Structure
    } -set {
        if {![string is boolean -strict $value]} {
            return -code error "expected boolean value but got '$value'"
        }
        set value [expr {!!$value}]
        if {![info exists Structure] || ($value != $Structure)} {
            my CancelDrag
            if {[dict size $Roots]} {
                my CaptureAll
            }
            set Structure $value
            if {[dict size $Roots]} {
                my Rebuild
            }
        }
    }
    property dockopts -get {
        return [my AppearanceDefaults dockopts]
    } -set {
        my SetAppearance dockopts $value
    }
    property structureopts -get {
        return [my AppearanceDefaults structureopts]
    } -set {
        my SetAppearance structureopts $value
    }
    property sashpreviewopts -get {
        return [my AppearanceDefaults sashpreviewopts]
    } -set {
        my SetAppearance sashpreviewopts $value
    }
    property width -get {
        return [$Hull cget -width]
    } -set {
        $Hull configure -width $value
    }
    property height -get {
        return [$Hull cget -height]
    } -set {
        $Hull configure -height $value
    }
    property padding -get {
        return [$Hull cget -padding]
    } -set {
        $Hull configure -padding $value
    }
    property borderwidth -get {
        return [$Hull cget -borderwidth]
    } -set {
        $Hull configure -borderwidth $value
    }
    property relief -get {
        return [$Hull cget -relief]
    } -set {
        $Hull configure -relief $value
    }
    property cursor -get {
        return [$Hull cget -cursor]
    } -set {
        $Hull configure -cursor $value
    }
    property takefocus -get {
        return [$Hull cget -takefocus]
    } -set {
        $Hull configure -takefocus $value
    }
    property style -get {
        return [$Hull cget -style]
    } -set {
        $Hull configure -style $value
        if {[dict size $Roots]} {
            my RefreshPageBackgrounds
            my RefreshContentBackgrounds
        }
        my HighlightSplit [dict getdef $Dock target {}] 1
    }
    property class -kind readable -get {
        return [$Hull cget -class]
    }
    self method new {args} {
        # Creates an instance, or prints constructor help without creating one.
        #  args - Widget pathname and constructor options, or -help.
        # Returns: The new object command, or an empty result for help.
        if {{-help} in $args} {
            ::splitlayout::CreationHelp {*}$args
            return
        }
        next {*}$args
    }
    self method create {name args} {
        # Creates a named instance, or prints constructor help without creating one.
        #  name - Initial TclOO object command name.
        #  args - Widget pathname and constructor options, or -help.
        # Returns: The new object command, or an empty result for help.
        if {{-help} in $args} {
            ::splitlayout::CreationHelp {*}$args
            return
        }
        next $name {*}$args
    }
    self method unknown {w args} {
        # Creates a layout using Tk-style widget-path syntax.
        #  w - New widget pathname, or an unrecognized class subcommand.
        #  option - Constructor option when w is a widget pathname; otherwise an argument to the inherited handler.
        #  value - Value for the preceding constructor option.
        #
        # A name beginning with a dot creates an instance with the options listed in the constructor.
        # Other names and their remaining arguments are delegated to the inherited unknown handler.
        #
        # Returns: The widget pathname on creation; otherwise the inherited handler result.
        # Synopsis: w ?option value ...?
        if {[string match .* $w]} {
            set instance [[self] new $w {*}$args]
            if {$instance eq {}} {
                return
            }
            return $w
        }
        next $w {*}$args
    }
    initialize {
        # the explicit-setting defaults for a node or content frame.
        variable PaneFields
        const PaneFields {header HeaderOptions leaf LeafOptions minimum Minimums rules ContentRules}
        variable ConstraintDefaults
        const ConstraintDefaults {-nohide 0 -nomove 0 -noundock 0 -nodestroy 0 -noresize 0 -minleaves 1 -maxleaves -1\
                                          -maxdepth -1 -locked 0 -lockedside {left right top bottom}}
    }
    constructor {args} {
        # Creates a split layout with one root leaf by default.
        #  -empty - Start with zero leaves. The first notebook page inherits this setting.
        #  path - New, non-root Tk widget pathname.
        #  -width width - Nonnegative requested hull width in pixels; default `800`.
        #  -height height - Nonnegative requested hull height in pixels; default `600`.
        #  -protectlastpane boolean - Keep the last docked pane on each populated page; default `false`.
        #  -opaqueresize boolean - Enable live sash resizing; default `true`.
        #  -resizeinterval ms - Minimum interval between live sash updates; default `0` (unrestricted).
        #  -sashpreview mode - Deferred preview mode: `window`, `inline`, or `none`; default `window`.
        #  -draghandles boolean - Enable rectangular docking headers on all leaves; default `false`.
        #  -lockbuttonmode mode - Lock-button side policy `all` or `outer`; default `all`.
        #  -tabrotate boolean - Rotate tab titles on side strips. Default `false`.
        #  -tabbuttonorient orientation - Arrange the + and scroll buttons layout on side strips, `vertical` (default)
        #    or `horizontal`.
        #  -tabposition side - Position tabs at the `top`, `bottom`, `left` or `right`.
        #  -tabmanagement mode - Select `native` (default) or `independent` page management at creation.
        #  -taboverflow mode - Compress tab labels or `scroll` them at natural width, default is `compress`.
        #  -tabaddbutton boolean - Show the notebook add button; default `true`.
        #  -menupostcommand prefix - Replace native posting of the header Add menu.
        #  -addpanechoicescommand prefix - Supply application pane types for each permitted **Add menu** placement.
        #  -headeractioncommand prefix - Pre-action callback for pane header buttons.
        #  -tabaddcommand prefix - Override the built-in tab creation action.
        #  -tabrenamevalcommand prefix - Validate a proposed tab title before committing it.
        #  -panerename boolean - Enable interactive pane title editing.
        #  -panerenamevalcommand prefix - Validate a proposed pane title before committing it.
        #  -tabrename boolean - Enable interactive editing of tab titles; default `true`.
        #  -tabclosebutton mode - Show the notebook tab close cross on `hover`, `always`, or never (`none`).
        #  -buttonimages dictionary - Optional pane header and notebook tab images; default built-in SVG icons.
        #  -headeropts dictionary - Header position, alignment, buttons, close action, border and separator color.
        #  -leafopts dictionary - Content background, border, focus outline and click focus.
        #  -tooltips boolean - Show Tklib tooltips when the optional package is available; default `true`.
        #  -showstructure boolean - Outline and inset all split regions; default `false`.
        #  -dockopts dictionary - Docking colors, preview line width, and detection distances; option-database defaults.
        #  -structureopts dictionary - Split outline colors, padding background, border width and spacing.
        #  -sashpreviewopts dictionary - Deferred sash preview color and width; option-database defaults.
        #
        # The hull is a ttk frame. Managed content frames and panedwindows are its immediate Tk children; their logical
        # layout hierarchy is stored separately. The object command takes the widget pathname. Existing widgets or
        # commands at that pathname, invalid sizes, and invalid options raise an error.
        #
        # Returns: Nothing.
        # Synopsis: path ?-empty? ?-width width? ?-height height? ?-opaqueresize boolean? ?-resizeinterval ms?
        # ?-sashpreview mode? ?-protectlastpane boolean? ?-draghandles boolean? ?-showstructure boolean?
        # ?-dockopts dictionary? ?-structureopts dictionary?
        # ?-sashpreviewopts dictionary? ?-headeropts dictionary? ?-leafopts dictionary? ?-tooltips boolean?
        # ?-buttonimages dictionary? ?-lockbuttonmode mode? ?-tabclosebutton mode? ?-tabrename boolean?
        # ?-tabmanagement mode?
        # ?-tabposition side? ?-tabrotate boolean? ?-tabbuttonorient orientation? ?-taboverflow mode?
        # ?-tabrenamevalcommand prefix? ?-panerename boolean? ?-panerenamevalcommand prefix?
        # ?-tabaddbutton boolean? ?-tabaddcommand prefix? ?-headeractioncommand prefix? ?-addpanechoicescommand prefix?
        # ?-menupostcommand prefix?
        foreach var {PanePress HeaderRefresh DirtyHeaders Icons LivePress NodeRules ContentRules Minimums Headers\
                             HeaderOptions LeafOptions Hidden Floating Roots AllowEmptyPages Book EditTab LastSelected\
                             TabAddIdle TabOrder TabCloseImages TabCloseSpecs DirtyTabClose Vacancies Settings Drag\
                             Dock Borders Panels Pending Nodes EditEntry EditFrame GripLayout} {
            set $var {}
        }
        set TabOffset 0
        set TabRowHeight 0
        set RevealTab {}
        set TooltipReady 0
        set Closing 0
        set Owned 0
        set Serial 0
        set options [argparse -inline -pfirst [::splitlayout::CreationArguments]]
        set W [dict get $options path]
        if {![string match .* $W] || ($W eq {.})} {
            return -code error {expected a new non-root Tk widget path}
        }
        if {[winfo exists $W] || [llength [info commands ::$W]]} {
            return -code error "window or command '$W' already exists"
        }
        set Hull [info object namespace [self]]::hull
        ttk::frame $W -style Splitlayout.TFrame
        set Owned 1
        rename ::$W $Hull
        dict for {key spec} $::splitlayout::managerResources {
            if {[dict exists $options $key]} {
                set value [dict get $options $key]
            } else {
                lassign $spec resource fallback
                set value [option get $W $resource [string toupper $resource 0 0]]
                if {$value eq {}} {
                    set value $fallback
                }
            }
            if {$key eq {tabmanagement}} {
                if {$value ni {native independent}} {
                    return -code error {expected -tabmanagement native or independent}
                }
                set TabManagement $value
                continue
            }
            if {($key in {width height}) && (![string is integer -strict $value] || $value < 0)} {
                return -code error "-$key must be nonnegative"
            }
            my configure -$key $value
        }
        foreach group [dict keys $::splitlayout::appearanceResources] {
            my configure -$group [dict get $options $group]
        }
        pack propagate $W 0
        set Tag [info object namespace [self]]::bindings
        foreach event {<FocusIn> <FocusOut>} {
            bind ${Tag}LeafFocus $event [namespace code {my RefreshLeafFocus %W}]
        }
        bind ${Tag}LeafClickFocus <<SplitlayoutFocusPane>> [namespace code {my FocusClickedPane %W}]
        bind ${Tag}Floating <Destroy> [namespace code {my FloatingDestroyed %W}]
        bind $Tag <<ThemeChanged>> [namespace code {my RefreshTheme}]
        bind $Tag <Map> [namespace code {my SyncOwner}]
        bind $Tag <Unmap> [namespace code {
            my CancelDrag
            my SyncOwner
        }]
        bind $Tag <Configure> [namespace code {my DockGeometry}]
        bind $Tag <Destroy> [namespace code {my HullDestroyed %W}]
        bindtags $W [linsert [bindtags $W] 0 $Tag]
        set Owner {}
        set ownerTag ${Tag}Owner
        bind $ownerTag <Configure> [namespace code {my OwnerChanged %W}]
        bind $ownerTag <Unmap> [namespace code {my OwnerUnmapped %W}]
        my SyncOwner
        set InitialLeaf {}
        if {[dict get $options empty]} {
            dict set AllowEmptyPages $W 1
        } else {
            set InitialLeaf [my NewLeaf {}]
        }
        dict set Roots $W $InitialLeaf
        my Rebuild
        rename [self] ::$W
    }
    destructor {
        # Destroys the layout and all of its content widgets.
        #
        # Cancels deferred dragging and pending geometry callbacks, removes the manager binding scripts and owner
        # bindtag, and destroys the owned hull. Also supports cleanup after partially completed construction.
        #
        # Returns: Nothing.
        set Closing 1
        if {[info exists TabAddIdle] && $TabAddIdle ne {}} {
            after cancel $TabAddIdle
        }
        my FinishTitleEdit 0
        if {[info exists HeaderRefresh] && ($HeaderRefresh ne {})} {
            after cancel $HeaderRefresh
        }
        if {[info exists Headers]} {
            dict for {grip id} $Headers {
                my ClearHeaderTips $grip
            }
        }
        if {[info exists TabCloseImages]} {
            foreach image [dict values $TabCloseImages] {
                image delete $image
            }
        }
        if {[info exists Icons]} {
            dict for {action icon} $Icons {
                image delete [lindex $icon 0]
            }
        }
        my CancelDrag
        if {[info exists Pending]} {
            dict for {id token} $Pending {
                after cancel $token
            }
        }
        if {[info exists Tag]} {
            if {[info exists Owner] && [winfo exists $Owner]} {
                set tags [bindtags $Owner]
                set index [lsearch -exact $tags ${Tag}Owner]
                if {$index >= 0} {
                    bindtags $Owner [lreplace $tags $index $index]
                }
            }
            foreach tag [list $Tag ${Tag}Sash ${Tag}Deferred ${Tag}Owner ${Tag}Floating ${Tag}TabDrag ${Tag}LeafFocus\
                                 ${Tag}LeafClickFocus] {
                foreach event [bind $tag] {
                    bind $tag $event {}
                }
            }
        }
        if {[info exists Owned] && $Owned && [winfo exists $W]} {
            destroy $W
        }
        ::splitlayout::cursors::Release [info object namespace [self]]
    }

    ### Public methods
    method root {args} {
        # Returns the current logical root node.
        #  tab - Optional tab returned by addtab. Defaults to the selected page.
        # Returns: The root node identifier, or empty for a page without a tree.
        # Synopsis: ?tab?
        argparse -pfirst -help {Return the root of the selected or specified page} {
            {tab -optional -default {} -help {Tab pathname returned by addtab}}
        }
        if {$tab eq {}} {
            set tab [my ActivePage]
        }
        return [dict get $Roots $tab]
    }
    method addtab {args} {
        # Adds a notebook tab. By default the first call adopts the existing tree, later calls create a root leaf.
        #  -empty - Allow zero leaves. The first tab adopts existing content. Later tabs with this flag start empty.
        #  title - Visible tab label.
        # Returns: Stable page pathname accepted by root and selecttab.
        # Synopsis: title ?-empty?
        argparse -pfirst -help {Add a tab containing an independent split tree} {
            {title -help {Tab label}}
            {-empty -boolean -help {Create a page that can hold zero leaves}}
        }
        my CancelDrag
        set first [expr {$Book eq {}}]
        set added {}
        set removed {}
        if {$first} {
            my CaptureAll
            my NewNotebook
        }
        set page [my NewPage $title]
        if {$first} {
            set removed [my AdoptPlainLayout $page $empty]
        } else {
            if {$empty} {
                set root {}
                dict set AllowEmptyPages $page 1
            } else {
                set root [my NewLeaf {}]
                set added [list $root]
            }
            dict set Roots $page $root
        }
        if {$first} {
            my Rebuild
            my SyncTabClose
        } else {
            if {$root ne {}} {
                my AttachNewLeaf $page $root
            }
            my UpdateTabClose [list $page]
            my ScheduleTabAdd
        }
        my Changed addtab $added $removed page $page index [$Book index $page] title $title
        my NotifySelection
        return $page
    }
    method addleaf {args} {
        # Creates the first leaf in a layout or page with zero leaves.
        #  tab - Optional target page. Defaults to the selected page or the plain layout.
        # Returns: The new root leaf identifier.
        # Synopsis: ?tab?
        argparse -pfirst -help {Create the first leaf in the current layout or a specified empty page} {
            {tab -optional -default {} -help {Empty page to populate; defaults to the current layout}}
        }
        if {$tab eq {}} {
            set tab [my ActivePage]
        }
        my CheckEmptyTab $tab
        set root [my NewLeaf {}]
        dict set Roots $tab $root
        my CancelDrag
        my AttachNewLeaf $tab $root
        my ScheduleTabAdd
        my Changed addleaf $root {} page $tab
        return $root
    }
    method tabs {args} {
        # Lists tab pathnames in notebook order. Empty for a plain layout.
        # Returns: List of tab pathnames.
        # Synopsis: {}
        argparse -pfirst -help {List notebook pages} {}
        if {$Book ne {}} {
            return [$Book tabs]
        }
        return {}
    }
    method tab {args} {
        # Returns the tab that owns a node or detached pane.
        #  id - Docked leaf or split ID, floating token, or hidden frame pathname.
        #
        # Floating and hidden panes use their remembered home tab. The lookup leaves the selected tab
        # unchanged. Unknown identifiers raise an error, including in a plain layout.
        #
        # Returns: Page pathname accepted by [tabtitle] and [selecttab], or empty for a plain layout.
        # Synopsis: id
        argparse -pfirst -help {Return the tab that owns a node or detached pane} {
            {id -help {Docked leaf or split ID, floating token, or hidden frame pathname}}
        }
        set page [my PanePage $id]
        if {$Book eq {}} {
            return {}
        }
        return $page
    }
    method tabtitle {args} {
        # Queries or sets a notebook tab label.
        #  tab - Page returned by addtab.
        #  text - New label, including empty. Omit to read the current label.
        # The -tabrenamevalcommand prefix can veto a change. See [Validating titles].
        # Returns: The current tab label.
        # Synopsis: tab ?text?
        # Enable help for the command itself. In the setter, -help is a literal tab label.
        set help {}
        if {$args eq {-help}} {
            set help [list -help {Query or set the title of a notebook page}]
        }
        set opts [argparse -inline -pfirst {*}$help {
            {tab -help {Page whose label to read or set}}
            {text -optional -help {New label, including empty; omit to query}}
        }]
        set tab [my CheckTab [dict get $opts tab]]
        if {[dict exists $opts text]} {
            my FinishTabEdit [expr {$tab ne $EditTab}]
            return [my SetTabTitle $tab [dict get $opts text]]
        }
        return [$Book tab $tab -text]
    }
    method edittab {args} {
        # Opens the inline title editor on a visible notebook tab.
        #  tab - Page returned by addtab.
        # Returns: The entry widget pathname.
        # Synopsis: tab
        argparse -pfirst -help {Edit the title of a visible notebook tab in place} {
            {tab -help {Page to edit}}
        }
        my CheckTab $tab
        if {!$TabRename} {
            return -code error {interactive tab renaming is disabled}
        }
        set entry $Book.tabEditor
        if {$EditTab eq $tab} {
            return $entry
        }
        my FinishTitleEdit 1
        my CancelDrag
        if {[my UsesTabViewport]} {
            set RevealTab $tab
            my ScheduleTabAdd
        }
        update idletasks
        set bounds [my TabBounds $tab]
        if {$bounds eq {}} {
            return -code error "tab '$tab' is not visible"
        }
        lassign $bounds x y width height
        set EditTab $tab
        ttk::entry $entry
        $entry insert 0 [$Book tab $tab -text]
        $entry selection range 0 end
        $entry icursor end
        if {[my TabAngle]} {
            # Keep a horizontal editor inside the visible notebook, extending toward the page.
            set width [expr {min([winfo width $Book],max($height,[winfo reqwidth $entry]))}]
            set height [expr {min([winfo height $W.tabViewport],[winfo reqheight $entry])}]
            set x [expr {$TabPosition eq "left" ? 0 : [winfo width $Book]-$width}]
            set y [expr {max($TabOffset,min($y,$TabOffset+[winfo height $W.tabViewport]-$height))}]
        }
        place $entry -x $x -y $y -width $width -height $height
        return [my ActivateTitleEditor $entry]
    }
    method deletetab {args} {
        # Destroys the page and the docked, hidden and floating content belonging to it.
        #  tab - Page returned by addtab.
        # All destruction constraints are checked before any pane is removed. Deleting the last
        # page returns the manager to a plain layout with zero leaves.
        # Returns: Nothing.
        # Synopsis: tab
        argparse -pfirst -help {Delete an owned tab and its content, respecting nodestroy} {
            {tab -help {Page to delete}}
        }
        my CheckTab $tab
        set detached [dict get [my DetachedByPage [list $tab]] $tab]
        my CheckTabDeletion $tab $detached
        my CancelDrag
        my FinishTabEdit [expr {$tab ne $EditTab}]
        set root [dict get $Roots $tab]
        set index [$Book index $tab]
        set title [$Book tab $tab -text]
        set removed [dict values $detached]
        foreach frame [dict values $detached] {
            destroy $frame
        }
        if {$root ne {}} {
            lappend removed {*}[my Drop $root]
            dict unset Vacancies $root
        }
        $Book forget $tab
        dict unset Roots $tab
        dict unset AllowEmptyPages $tab
        if {$TabManagement eq {independent}} {
            destroy [my PageBody $tab]
        }
        destroy $tab
        if {![dict size $Roots]} {
            my RestorePlainLayout
        }
        my ScheduleTabAdd
        my RefreshMinimums
        my Changed deletetab {} $removed page $tab index $index title $title
        my NotifySelection
        return
    }
    method movetab {args} {
        # Reorders one notebook page relative to another, preserving the selection and both trees.
        #  tab - Page to move.
        #  -before page - Insert immediately before this page.
        #  -after page - Insert immediately after this page.
        # Returns: The moved page pathname.
        # Synopsis: tab -before page|-after page
        set opts [argparse -inline -pfirst -help {Move a tab before or after another tab} {
            {tab -help {Page to move}}
            {-before= -help {Insert before this page}}
            {-after= -help {Insert after this page}}
        }]
        if {[dict exists $opts before] == [dict exists $opts after]} {
            return -code error {movetab requires exactly one of -before or -after}
        }
        set tab [my CheckTab [dict get $opts tab]]
        set after [dict exists $opts after]
        set target [my CheckTab [dict get $opts [expr {$after ? {after} : {before}}]]]
        if {$tab ne $target} {
            set from [$Book index $tab]
            set at [$Book index $target]
            incr at [expr {$after - ($from < $at)}]
            if {$from != $at} {
                my CancelDrag
                my FinishTabEdit 1
                $Book insert $at $tab
                my ScheduleTabAdd
                my Changed movetab {} {} page $tab oldindex $from index $at
            }
        }
        return $tab
    }
    method tabscroll {args} {
        # Scrolls the tab labels one viewport toward the beginning or end of the strip.
        #  direction - Left or up for previous labels, right or down for subsequent labels.
        # Returns: Pixel offset from the start of the strip; zero when all tabs fit.
        # Synopsis: left|right|up|down
        argparse -pfirst -help {Scroll the tab strip without changing the selected page} {
            {direction -enum {left right up down} -help {Scroll toward previous or subsequent labels}}
        }
        if {![my UsesTabViewport] || ($Book eq {})} {
            return 0
        }
        my FinishTabEdit 1
        set RevealTab {}
        my PlaceScrollTabs $direction
        return $TabOffset
    }
    method selecttab {args} {
        # Selects a tab or queries the current selection.
        #  page - Optional page returned by addtab.
        # Returns: Selected page pathname, or empty for a plain layout.
        # Synopsis: ?page?
        argparse -pfirst -help {Select a notebook page or return the current selection} {
            {tab -optional -default {} -help {Page to select}}
        }
        if {$tab ne {}} {
            my CheckTab $tab
            my CancelDrag
            $Book select $tab
            set RevealTab $tab
            my ScheduleTabAdd
            my NotifySelection
        }
        if {$Book ne {}} {
            return [$Book select]
        }
        return
    }
    method type {args} {
        # Returns the type of a logical node.
        #  id - Existing logical node identifier.
        #
        # Returns: The string leaf or split.
        # Synopsis: id
        argparse -pfirst -help {Return the type of a logical node: leaf or split} {
            {id -help {Existing logical node identifier}}
        }
        my Check $id
        return [dict get $Nodes $id type]
    }
    method parent {args} {
        # Returns the logical parent of a node.
        #  id - Existing logical node identifier.
        #
        # This relationship is independent of the actual Tk widget parent.
        #
        # Returns: The parent node identifier, or an empty string for the root.
        # Synopsis: id
        argparse -pfirst -help {Return the logical parent identifier, or empty for the root} {
            {id -help {Existing logical node identifier}}
        }
        my Check $id
        return [dict get $Nodes $id parent]
    }
    method widget {args} {
        # Returns the widget associated with a logical node.
        #  id - Existing logical node identifier.
        #
        # Returns: The outer geometry widget: a leaf wrapper when handles, a border or the focus outline are enabled, a
        # split wrapper with showstructure, or the content frame/native panedwindow otherwise. Use panedwindow to access
        # a split's native widget.
        # Synopsis: id
        argparse -pfirst -help {Return the outer geometry widget associated with a logical node} {
            {id -help {Existing logical node identifier}}
        }
        my Check $id
        if {[dict exists $Borders $id]} {
            return [dict get $Borders $id]
        }
        if {([my type $id] eq {leaf}) && [dict exists $Panels $id]} {
            return [dict get $Panels $id pane]
        }
        return [dict get $Nodes $id widget]
    }
    method panedwindow {args} {
        # Returns the native panedwindow of a split, independently of structure visibility.
        #  id - Existing split identifier.
        #
        # Returns: The native ttk panedwindow pathname. Leaf identifiers raise an error.
        # Synopsis: id
        argparse -pfirst -help {Return the native ttk panedwindow of a split} {
            {id -help {Existing split node identifier}}
        }
        my Check $id split
        return [dict get $Nodes $id widget]
    }
    method frame {args} {
        # Returns the retained content frame of a docked, floating, or hidden pane.
        #  id - Docked leaf ID, floating token, or hidden frame.
        #
        # Raises an error if the node is unknown or is a split.
        #
        # Returns: The content frame pathname, unchanged across docking transitions.
        # Synopsis: id
        argparse -pfirst -help {Return the retained content frame of a docked, floating, or hidden pane} {
            {id -help {Docked leaf ID, floating token, or hidden frame}}
        }
        if {[dict exists $Hidden $id]} {
            return $id
        }
        if {[dict exists $Floating $id]} {
            return [my FloatingFrame $id]
        }
        my Check $id leaf
        return [dict get $Nodes $id widget]
    }
    method state {args} {
        # Returns the layout state of a retained content frame.
        #  frame - Exact content frame pathname returned by [frame].
        #
        # The state follows the pane across tab changes, docking and hiding. Unknown frames and frames
        # owned by another manager raise an error.
        #
        # Returns: One of `docked`, `floating` or `hidden`.
        # Synopsis: frame
        argparse -pfirst -help {Return the layout state of a retained content frame} {
            {frame -help {Content frame pathname returned by the frame command}}
        }
        if {[dict exists $Hidden $frame]} {
            return hidden
        }
        if {[my FloatingToken $frame] ne {}} {
            return floating
        }
        dict for {id data} $Nodes {
            if {[dict get $data type] eq {leaf} && [dict get $data widget] eq $frame} {
                return docked
            }
        }
        return -code error "unknown content frame '$frame'"
    }
    method panes {args} {
        # Lists pane identifiers across all pages or on one page.
        #  -state stateList - States to include. Defaults to all three. An empty list selects none.
        #  -tab page - Page returned by [addtab]. Empty selects the active page. Omit for all pages.
        #
        # Floating and hidden panes belong to their remembered home page. Filter order and repeated states
        # do not affect the order or number of matches. Use [leaves] to traverse a particular subtree.
        #
        # Returns: Docked leaf IDs in tab and depth-first order, then floating tokens and hidden frame paths,
        # each in registration order.
        # Synopsis: ?-state stateList? ?-tab page?
        set opts [argparse -inline -pfirst -help {List pane identifiers by state and page} {
            {-state= -default {docked floating hidden} -help {List of states to include: docked, floating, hidden}}
            {-tab= -help {Restrict results to one home page; empty selects the active page}}
        }]
        set states [dict get $opts state]
        my CheckPaneStates $states
        set page {}
        if {[dict exists $opts tab]} {
            set page [dict get $opts tab]
            if {$page eq {}} {
                set page [my ActivePage]
            } else {
                my CheckTab $page
            }
        }
        set result {}
        if {{docked} in $states} {
            if {$page ne {}} {
                set pages [list $page]
            } elseif {$Book eq {}} {
                set pages [list $W]
            } else {
                set pages [my tabs]
            }
            foreach tab $pages {
                set root [dict get $Roots $tab]
                if {$root ne {}} {
                    lappend result {*}[my leaves $root]
                }
            }
        }
        if {{floating} in $states} {
            dict for {token data} $Floating {
                if {($page eq {}) || ([dict get $data placement page] eq $page)} {
                    lappend result $token
                }
            }
        }
        if {{hidden} in $states} {
            dict for {frame placement} $Hidden {
                if {($page eq {}) || ([dict get $placement page] eq $page)} {
                    lappend result $frame
                }
            }
        }
        return $result
    }
    method contents {args} {
        # Lists immediate application widgets in one pane or across the layout.
        #  id - Docked leaf ID, floating token, or hidden frame. Omit to include all panes.
        #
        # Each pane contributes its direct Tk children in stacking order, including unmapped widgets.
        # A widget placed with -in from another parent belongs to its actual Tk parent.
        # Content frames and floating header decorations are excluded. An empty pane contributes no widgets.
        # A split or unknown identifier raises an error.
        #
        # Returns: A flat list of widget paths in tab and pane order, followed by floating and hidden content.
        # Synopsis: ?id?
        argparse -pfirst -help {List immediate application widgets in one pane or across the layout} {
            {id -optional -default {} -help {Docked leaf ID, floating token, or hidden frame}}
        }
        if {[llength $args]} {
            set ids [list $id]
        } else {
            set ids [my panes]
        }
        set result {}
        foreach pane $ids {
            lappend result {*}[my ApplicationWidgets $pane [winfo children [my frame $pane]]]
        }
        return $result
    }
    method hasfocus {args} {
        # Tests whether the pane contains the current keyboard focus.
        #  id - Docked leaf ID, floating token, or hidden frame.
        #
        # Includes the content frame, header and their descendants. Hidden panes return 0.
        # An unknown identifier or a split raises the same error as [frame].
        #
        # Returns: 1 if the pane contains focus, otherwise 0.
        # Synopsis: id
        argparse -pfirst -help {Test whether a pane contains the current keyboard focus} {
            {id -help {Docked leaf ID, floating token, or hidden frame}}
        }
        set frame [my frame $id]
        if {[dict exists $Hidden $id]} {
            return 0
        }
        return [my HasPaneFocus $frame [dict getdef $Panels $id pane $frame]]
    }
    method children {args} {
        # Returns the immediate logical children of a node.
        #  id - Existing logical node identifier.
        #
        # Returns: Child identifiers in pane order, or an empty list for a leaf.
        # Synopsis: id
        argparse -pfirst -help {Return immediate child identifiers in pane order; leaves have no children} {
            {id -help {Existing logical node identifier}}
        }
        my Check $id
        if {[my type $id] eq {leaf}} {
            return
        }
        return [dict get $Nodes $id children]
    }
    method leaves {args} {
        # Collects the leaves below a logical node.
        #  id - Subtree root identifier; empty selects the layout root.
        #
        # Traversal follows pane order recursively. A leaf includes itself.
        #
        # Returns: A list of leaf identifiers in depth-first pane order.
        # Synopsis: ?id?
        argparse -pfirst -help {Return leaf identifiers in depth-first pane order, including the node itself when\
                                        it is a leaf} {
            {id -optional -default {} -help {Subtree root; omit or pass empty to use the layout root}}
        }
        if {$id eq {}} {
            set id [dict get $Roots [my ActivePage]]
            if {$id eq {}} {
                return {}
            }
        }
        my Check $id
        if {[my type $id] eq {leaf}} {
            return [list $id]
        }
        set result {}
        foreach child [my children $id] {
            lappend result {*}[my leaves $child]
        }
        return $result
    }
    method node {args} {
        # Finds the logical node associated with an exact widget pathname.
        #  path - Managed content frame, pane wrapper, or panedwindow pathname.
        #
        # This method does not search ancestors; use locate for application widgets inside a content frame.
        #
        # Returns: The node identifier, or an empty string when no node matches.
        # Synopsis: path
        argparse -pfirst -help {Find a logical node by its exact managed widget pathname; does not search ancestors} {
            {path -help {Managed content frame, pane wrapper, split wrapper, or native panedwindow}}
        }
        dict for {id border} $Borders {
            if {$border eq $path} {
                return $id
            }
        }
        dict for {id panel} $Panels {
            if {[dict get $panel pane] eq $path} {
                return $id
            }
        }
        dict for {id data} $Nodes {
            if {[dict get $data widget] eq $path} {
                return $id
            }
        }
        return
    }
    method locate {args} {
        # Finds the pane containing an application widget.
        #  path - Widget pathname to locate.
        #  -state stateList - States to include. Defaults to docked. An empty list selects none.
        #
        # Walks the actual Tk parent chain, considering only panes owned by this manager.
        # A split panedwindow does not identify a pane. The filter accepts the same states as [panes].
        #
        # Returns: A docked leaf ID, floating token or hidden frame pathname suitable for [tab], [frame]
        # and [header]. Returns empty for a missing, unrelated or excluded widget.
        # Synopsis: path ?-state stateList?
        argparse -pfirst -help {Find the pane containing an application widget by walking its Tk parents} {
            {path -help {Widget pathname; missing or unrelated widgets return empty}}
            {-state= -default docked -help {List of states to include: docked, floating, hidden}}
        }
        my CheckPaneStates $state
        if {![llength $state] || ![winfo exists $path]} {
            return
        }
        while {($path ne {}) && ($path ne $W)} {
            if {({hidden} in $state) && [dict exists $Hidden $path]} {
                return $path
            }
            if {({floating} in $state) && ([set token [my FloatingToken $path]] ne {})} {
                return $token
            }
            if {{docked} in $state} {
                set id [my node $path]
                if {($id ne {}) && ([my type $id] eq {leaf})} {
                    return $id
                }
            }
            set path [winfo parent $path]
        }
        return
    }
    method container {args} {
        # Returns the geometry container for a managed node.
        #  value - Logical node identifier or exact managed widget pathname.
        #
        # The container can differ from the actual Tk parent. Unknown identifiers and unmanaged paths raise an error.
        #
        # A node identifier or wrapper path resolves to the outer geometry container. A content frame pathname
        # resolves to its pane wrapper when handles are enabled. A native panedwindow path resolves to its
        # enclosing split wrapper when showstructure is enabled.
        # A tab root reports its public page identifier in both tab management modes.
        # Returns: The hull, notebook page, parent panedwindow, or enclosing leaf/split wrapper as appropriate.
        # Synopsis: value
        argparse -pfirst -help {Return the geometry container of a managed node or exact managed widget} {
            {value -help {Logical node identifier or exact managed widget pathname}}
        }
        if {[dict exists $Nodes $value]} {
            set id $value
        } else {
            set id [my node $value]
            if {$id eq {}} {
                return -code error "not a managed node or widget: '$value'"
            }
        }
        if {[dict exists $Panels $id] && $value eq [my frame $id]} {
            return [my widget $id]
        }
        if {[dict exists $Borders $id] && $value eq [my panedwindow $id]} {
            return [my widget $id]
        }
        set parent [my parent $id]
        if {$parent eq {}} {
            return [my PageOfRoot $id]
        }
        return [my panedwindow $parent]
    }
    method snapshot {args} {
        # Saves all pages and detached panes as a versioned Tcl dictionary.
        #
        # Returns: Layout data keyed by logical node IDs and saved content frame paths.
        # Synopsis: {}
        argparse -pfirst -help {Save the layout, including hidden and floating panes} {}
        my CaptureAll
        set pages {}
        set tabs [my tabs]
        foreach page [expr {$Book eq {} ? [list $W] : $tabs}] {
            set record [dict create page $page root [dict get $Roots $page] empty [dict exists $AllowEmptyPages $page]]
            if {$Book ne {}} {
                dict set record title [$Book tab $page -text]
            }
            lappend pages $record
        }
        set nodes {}
        set panes {}
        dict for {id node} $Nodes {
            set record [dict remove $node widget parent]
            if {[dict get $record type] eq {leaf}} {
                set frame [dict get $node widget]
                dict set record frame $frame
                dict set panes $frame [dict create state docked]
            }
            dict set nodes $id $record
        }
        dict for {frame placement} $Hidden {
            dict set panes $frame [dict create state hidden placement [dict remove $placement window]]
            if {[dict exists $placement window]} {
                dict set panes $frame window [dict get $placement window]
            }
        }
        dict for {token data} $Floating {
            set frame [dict get $data frame]
            dict set panes $frame [dict create state floating placement [dict get $data placement]\
                                           window [dict remove [my floating $token] id frame]]
        }
        classvariable PaneFields
        dict for {frame record} $panes {
            dict for {key table} $PaneFields {
                if {[dict exists [set $table] $frame]} {
                    dict set panes $frame $key [dict get [set $table] $frame]
                }
            }
        }
        set initial [expr {[info exists InitialLeaf] ? $InitialLeaf : {}}]
        if {![dict exists $Nodes $initial] || [my type $initial] ne {leaf}} {
            set initial {}
        }
        set vacancies {}
        foreach id [dict values $Roots] {
            if {($id ne {}) && [my UnusedVacancy $id]} {
                lappend vacancies $id
            }
        }
        return [dict create version 1 serial $Serial pages $pages selected [my selecttab] nodes $nodes panes $panes\
                        rules $NodeRules vacancies $vacancies initial $initial]
    }
    method restore {args} {
        # Restores a snapshot into an empty manager or one with its unused constructor leaf.
        #  description - Dictionary returned by snapshot.
        #
        # Returns: Dictionary mapping every saved frame path to its new, empty content frame.
        # Synopsis: description
        argparse -pfirst -help {Restore saved layout data and return the content frame mapping} {
            {description -help {Versioned layout dictionary}}
        }
        set root [dict getdef $Roots $W {}]
        if {($Book ne {}) || [dict size $Hidden] || [dict size $Floating] ||\
                    (($root ne {}) && (![info exists InitialLeaf] || ![my InitialLeafUnused $root]))} {
            return -code error {restore requires a fresh or empty layout}
        }
        set parents [my CheckSnapshot $description]
        # Keep the old frame and decorations alive until all new Tk resources have been accepted.
        set oldChildren [winfo children $W]
        set oldSerial $Serial
        set saved {}
        foreach var {Nodes Roots AllowEmptyPages InitialLeaf Book Hidden Floating Vacancies HeaderOptions LeafOptions
                     Minimums ContentRules NodeRules Panels Borders Headers GripLayout DirtyHeaders DirtyTabClose
                     LastSelected} {
            if {[info exists $var]} {
                dict set saved $var [set $var]
            }
            set $var {}
        }
        try {
            set Serial [expr {max($Serial,[dict get $description serial])}]
            set frames [my InstallSnapshot $description $parents pageMap]
        } on error {message options} {
            dict for {id timer} $Pending {
                after cancel $timer
            }
            set Pending {}
            foreach child [winfo children $W] {
                if {$child ni $oldChildren} {
                    destroy $child
                }
            }
            dict for {var value} $saved {set $var $value}
            set Serial $oldSerial
            my Rebuild
            return -options $options $message
        }
        set removed {}
        if {$root ne {}} {
            set removed [list [dict get $saved Nodes $root widget]]
            destroy {*}$removed
            if {[dict exists $saved Panels $root]} {
                destroy [dict get $saved Panels $root pane]
            }
        }
        set added {}
        dict for {id node} $Nodes {
            if {([dict get $node type] eq {leaf}) && ![my UnusedVacancy $id]} {
                lappend added $id
            }
        }
        my Changed restore $added $removed frames $frames pages $pageMap
        return $frames
    }
    method tree {args} {
        # Returns a recursive snapshot of the logical layout hierarchy.
        #  id - Subtree root identifier; empty selects the layout root.
        #
        # Each node dictionary contains id, type, parent, widget, and children. With handles, a border or a focus
        # outline enabled, widget is the wrapper for a leaf. Leaf dictionaries also contain the application content
        # frame as frame, with an empty children list. Split dictionaries contain orient and proportions; two-child
        # splits also contain ratio. With showstructure, widget is the enclosing split wrapper. The panedwindow field
        # always names the native split widget. Split children are nested node dictionaries in pane order.
        #
        # Proportions are refreshed from usable geometry unless application is pending.
        #
        # Returns: A nested dictionary describing the requested logical subtree, or empty for a rootless page.
        # Synopsis: ?id?
        argparse -pfirst -help {Return a recursive dictionary snapshot of the logical layout hierarchy} {
            {id -optional -default {} -help {Subtree root; omit or pass empty to use the layout root}}
        }
        if {$id eq {}} {
            set id [dict get $Roots [my ActivePage]]
            if {$id eq {}} {
                return {}
            }
        }
        my Check $id
        set result [dict merge [dict create id $id] [dict get $Nodes $id]]
        dict set result widget [my widget $id]
        if {[my type $id] eq {leaf}} {
            dict set result frame [my frame $id]
            dict set result children {}
        } else {
            dict set result panedwindow [my panedwindow $id]
            dict set result proportions [my proportions $id]
            if {[llength [my children $id]] == 2} {
                dict set result ratio [lindex [dict get $result proportions] 0]
            }
            dict set result children [lmap child [my children $id] {my tree $child}]
        }
        return $result
    }
    method widgets {args} {
        # Returns a recursive snapshot of the actual Tk widget hierarchy.
        #  path - Widget subtree root; empty selects the layout hull.
        #
        # The pathname must exist and be the hull or one of its Tk descendants. This hierarchy includes application
        # widgets and is independent of the logical tree returned by tree.
        #
        # Returns: A nested widget dictionary with path, parent, class, manager, container, and children.
        # Synopsis: ?path?
        argparse -pfirst -help {Return a recursive dictionary snapshot of the actual Tk widget hierarchy} {
            {path -optional -default {} -help {Widget subtree root within this manager; omit or pass empty to use its\
                                                       hull}}
        }
        if {$path eq {}} {
            set path $W
        }
        if {![winfo exists $path]} {
            return -code error "bad window path name '$path'"
        }
        set ancestor $path
        while {($ancestor ne {}) && ($ancestor ne $W)} {
            set ancestor [winfo parent $ancestor]
        }
        if {$ancestor ne $W} {
            return -code error "window '$path' is outside $W"
        }
        return [my WidgetTree $path]
    }
    method constraints {args} {
        # Queries or atomically updates restrictions for a node, floating token, or hidden frame.
        #  id - Leaf ID, split ID, floating token, or hidden frame.
        #  option - Optional single constraint name to query, or option/value pairs to update.
        #
        # Leaf flags follow content; split flags and subtree limits belong to node identity. Movement flags and locked
        # apply to content. Floating and hidden panes have no assignable subtree limits. Queries include defaults and
        # settings for this identifier. Protected descendants can also block deletion. Locked protects selected
        # incoming placement edges and sets both movement flags.
        #
        # Returns: One queried value, or the settings dictionary for this identifier, including defaults.
        # Synopsis: id ?option? | id ?-nomove boolean? ?-noundock boolean? ?-nodestroy boolean? ?-nohide boolean?
        # ?-noresize boolean? ?-locked boolean? ?-lockedside sides? ?-minleaves count?
        # ?-maxleaves count? ?-maxdepth depth?

        # A two-argument call is a query. Protect its option name from switch parsing.
        if {[llength $args] == 2} {
            set args [linsert $args 1 --]
        }
        set parsed [argparse -inline -pfirst -help {Query or atomically update node restrictions; omit options\
                                                            to query all, or give one option to query it} {
            {id -help {Leaf ID, split ID, floating token, or hidden frame}}
            {option -optional -help {Single constraint name to query; omit to query all}}
            {-nomove= -type boolean -help {Block direct leaf movement and swaps; ancestors remain movable}}
            {-nohide= -type boolean -help {Prevent hiding this content}}
            {-noundock= -type boolean -help {Prevent undocking this leaf; docking and desktop movement remain allowed}}
            {-nodestroy= -type boolean -help {Prevent deletion; protected descendants also protect their ancestors}}
            {-noresize= -type boolean -help {Prevent sash and proportion changes affecting this node}}
            {-locked= -type boolean -help {Set nomove and noundock together and enable lockedside protection; configure\
                                                   separately from those flags}}
            {-lockedside= -help {Blocked incoming placement edges: left, right, top, bottom; empty allows all edges}}
            {-minleaves= -help {Minimum descendant leaves while retaining this subtree; nonnegative}}
            {-maxleaves= -help {Maximum descendant leaves; -1 means unlimited}}
            {-maxdepth= -help {Maximum nesting depth below this node; -1 means unlimited}}
        }]
        set id [dict get $parsed id]
        set opts [dict remove $parsed id option]
        if {[dict exists $parsed option] && [dict size $opts]} {
            return -code error {cannot combine a constraint query with updates}
        }
        classvariable ConstraintDefaults
        set floating [expr {[dict exists $Floating $id] || [dict exists $Hidden $id]}]
        set leaf [expr {$floating || ([my type $id] eq {leaf})}]
        set current $ConstraintDefaults
        if {!$floating && [dict exists $NodeRules $id]} {
            set current [dict merge $current [dict get $NodeRules $id]]
        }
        if {$leaf} {
            set frame [my frame $id]
            if {[dict exists $ContentRules $frame]} {
                set current [dict merge $current [dict get $ContentRules $frame]]
            }
        }
        if {[dict exists $parsed option]} {
            set option [dict get $parsed option]
            if {![dict exists $current $option]} {
                return -code error "unknown constraint '$option'"
            }
            return [dict get $current $option]
        }
        if {![dict size $opts]} {
            return $current
        }
        if {[dict exists $opts locked]} {
            if {[dict exists $opts nomove] || [dict exists $opts noundock]} {
                return -code error {use -locked separately from -nomove and -noundock}
            }
            dict set opts nomove [dict get $opts locked]
            dict set opts noundock [dict get $opts locked]
        }
        set nodes $NodeRules
        set contents $ContentRules
        dict for {key value} $opts {
            set option -$key
            if {$key in {nomove noundock nohide nodestroy noresize locked}} {
                if {!$leaf && $key in {nomove noundock nohide locked}} {
                    return -code error "$option applies only to leaf or floating content"
                }
                set value [expr {!!$value}]
                if {$leaf} {
                    dict set contents $frame $option $value
                } else {
                    dict set nodes $id $option $value
                }
            } elseif {$key eq {lockedside}} {
                if {!$leaf} {
                    return -code error {-lockedside applies only to leaf or floating content}
                }
                my CheckLockedSides $value {unknown locked side '%s': expected left, right, top, or bottom}
                set sides {}
                foreach side {left right top bottom} {
                    if {$side in $value} {
                        lappend sides $side
                    }
                }
                dict set contents $frame -lockedside $sides
            } else {
                if {$floating} {
                    return -code error {subtree limits require a docked node}
                }
                my CheckConstraintLimit $option $value
                dict set nodes $id $option [expr {$value+0}]
            }
        }
        # Relaxing either movement flag also releases the locked boundary restriction.
        if {$leaf && [dict exists $contents $frame]} {
            set flags [dict merge $ConstraintDefaults [dict get $contents $frame]]
            if {![dict get $flags -nomove] || ![dict get $flags -noundock]} {
                dict set contents $frame -locked 0
            }
        }
        my ValidateLimits $Nodes $nodes {}
        if {($nodes ne $NodeRules) || ($contents ne $ContentRules)} {
            my CancelDrag
            set NodeRules $nodes
            set ContentRules $contents
            if {$Book ne {}} {
                dict set DirtyTabClose [my PanePage $id] 1
            }
            my RefreshHeaders
        }
        return [my constraints $id]
    }
    method minsize {args} {
        # Gets or sets the minimum content-area dimensions of a docked, floating, or hidden pane.
        #  id - Docked leaf ID, floating token, or hidden frame; splits cannot own content minima.
        #  width - Optional nonnegative integer minimum content width in pixels.
        #  height - Optional nonnegative integer minimum content height; must accompany width.
        #
        # Defaults to {0 0}. The values follow content through retained splits, swaps, moves, and docking.
        # Header and border space is added by requiredsize. Validation is atomic; setting cancels active gestures.
        # Returns: The content minimum as {width height}.
        # Synopsis: id ?width height?
        set opts [argparse -inline -pfirst -help {Query or set content minimum size; width and height must be\
                                                          supplied together} {
            {id -help {Docked leaf ID, floating token, or hidden frame; splits cannot own content minima}}
            {width -optional -help {Minimum content width in pixels, from 0 to 2147483647; omit to query}}
            {height -optional -help {Minimum content height in pixels, from 0 to 2147483647; required with width}}
        }]
        set frame [my frame [dict get $opts id]]
        if {[dict exists $opts width] != [dict exists $opts height]} {
            return -code error {minsize requires both width and height}
        }
        if {[dict exists $opts width]} {
            set size {}
            foreach key {width height} {
                set value [dict get $opts $key]
                if {![string is entier -strict $value] || ($value < 0) || ($value > 2147483647)} {
                    return -code error {minimum dimensions must be integers from 0 to 2147483647}
                }
                lappend size [expr {$value+0}]
            }
            my CancelDrag
            dict set Minimums $frame $size
            my RefreshMinimums
        }
        if {[dict exists $Minimums $frame]} {
            return [dict get $Minimums $frame]
        }
        return {0 0}
    }
    method requiredsize {args} {
        # Calculates a node's minimum outer size, including manager-owned decoration.
        #  id - Leaf ID, split ID, floating token, or hidden frame.
        #
        # Splits sum child minima and themed sashes along their orientation, and take the maximum across it.
        # Includes header/button space, leaf borders, and split outlines/padding. Does not include hull padding,
        # native window decorations, or application widget requests. This query does not resize the owner window.
        # Returns: A two-element {width height} list in pixels.
        # Synopsis: id
        set opts [argparse -inline -pfirst -help {Return minimum outer width and height, including managed\
                                                          decoration, without resizing the owner window} {
            {id -help {Leaf ID, split ID, floating token, or hidden frame}}
        }]
        set id [dict get $opts id]
        if {![dict exists $Floating $id] && ![dict exists $Hidden $id] && ([my type $id] eq {split})} {
            set horizontal [expr {[dict get $Nodes $id orient] eq {horizontal}}]
            set along 0
            set across 0
            foreach child [my children $id] {
                lassign [my requiredsize $child] w h
                incr along [expr {$horizontal ? $w : $h}]
                set across [expr {max($across,$horizontal ? $h : $w)}]
            }
            incr along [expr {([llength [my children $id]]-1)*[my SashThickness $id]}]
            set inset [expr {$Structure ? 2*([dict get $Settings structureopts -borderwidth]+\
                                                     [dict get $Settings structureopts -padding]) : 0}]
            return [expr {$horizontal ? [list [expr {$along+$inset}] [expr {$across+$inset}]] :\
                                  [list [expr {$across+$inset}] [expr {$along+$inset}]]}]
        }
        set frame [my frame $id]
        set leaf [my LeafSettings $frame]
        set header [my HeaderSettings $frame]
        lassign [my minsize $id] w h
        set inset [expr {2*[my LeafInset $leaf]}]
        if {$Handles} {
            lassign [my HeaderMetrics $id [my HeaderGrip $id]] height side
            set buttons [expr {$side*[llength [dict get $header -buttons]]}]
            set w [expr {max($w,$buttons+8+([dict get $leaf -border] ? 0 : 2*[dict get $header -borderwidth]))}]
            incr h $height
        }
        return [list [expr {$w+$inset}] [expr {$h+$inset}]]
    }
    method editpane {args} {
        # Opens the inline title editor on a visible docked or floating header.
        #  id - Docked leaf or floating token.
        # Returns: The entry widget pathname.
        # Synopsis: id
        argparse -pfirst -help {Edit a visible pane title in place} {
            {id -help {Docked leaf or floating token}}
        }
        if {!$PaneRename} {
            return -code error {interactive pane renaming is disabled}
        }
        set frame [my frame $id]
        set grip [my HeaderGrip $id]
        if {($grip eq {}) || ![winfo viewable $grip]} {
            return -code error "pane '$id' has no visible header"
        }
        if {$EditFrame eq $frame} {
            return $EditEntry
        }
        my FinishTitleEdit 1
        my CancelDrag
        set entry $grip.titleEditor
        ttk::entry $entry
        set EditFrame $frame
        $entry insert 0 [dict get [my HeaderSettings $frame] -title]
        $entry selection range 0 end
        $entry icursor end
        my DrawGrip $grip
        return [my ActivateTitleEditor $entry]
    }
    method header {args} {
        # Query or update header settings for a docked leaf, floating token or hidden frame.
        #  id - Content identifier.
        #  option - Single effective option to query.
        # Use inherit to reset one override. For flat separators see [Styling panes and tab controls].
        # Titles are always literal; an empty title clears the heading.
        # The -panerenamevalcommand prefix may reject the entire update. See [Validating titles].
        # Returns: The effective settings dictionary, or one option value.
        # Synopsis: id ?option? | id ?-title text? ?-buttons list? ?-closeaction action? ?-titlealign align?
        # ?-position position? ?-buttonside side? ?-borderwidth pixels? ?-relief relief? ?-adddepth levels?
        # ?-separatorcolor color?
        if {([llength $args] == 2) && ([lindex $args 1] ne {-help})} {
            set args [linsert $args 1 --]
        }
        set help {}
        if {([llength $args] <= 2) && ([lindex $args end] eq {-help})} {
            set help [list -help {Query or configure a content header}]
        }
        set parsed [argparse -inline -pfirst {*}$help {
            {id -help {Docked leaf, floating token or hidden frame}}
            {option -optional -help {Single effective header option}}
            {-separatorcolor= -help {Flat separator color, empty to hide, or inherit}}
            {-title= -help {Literal pane heading; empty clears it}}
            {-buttons= -help {Visible buttons, or inherit}}
            {-adddepth= -help {Maximum ancestor levels in the add menu, empty for unlimited, or inherit}}
            {-closeaction= -help {destroy, hide, none or inherit}}
            {-titlealign= -help {left, center, right or inherit}}
            {-position= -help {top, bottom or inherit}}
            {-buttonside= -help {left, right or inherit}}
            {-borderwidth= -help {Nonnegative pixel width or inherit}}
            {-relief= -help {Tk relief or inherit}}
        }]
        return [my ContentAppearance header $parsed]
    }
    method leaf {args} {
        # Query or update background, border and focus settings for a docked leaf, floating token or hidden frame.
        #  id - Content identifier.
        #  option - Single effective option to query.
        # Use inherit to reset one override. Settings follow the application frame through layout edits.
        # Returns: The effective settings dictionary, or one option value.
        # Synopsis: id ?option? | id ?-background color? ?-border boolean? ?-borderwidth pixels? ?-color color?
        # ?-relief relief? ?-focusonclick boolean? ?-focusoutline boolean? ?-focuscolor color? ?-focuswidth pixels?
        if {([llength $args] == 2) && ([lindex $args 1] ne {-help})} {
            set args [linsert $args 1 --]
        }
        set parsed [argparse -inline -pfirst -help {Query or configure content background, border and focus settings} {
            {id -help {Docked leaf, floating token or hidden frame}}
            {option -optional -help {Single effective leaf option}}
            {-background= -help {Content frame color or inherit}}
            {-focusonclick= -help {Focus passive content on a primary click: boolean or inherit}}
            {-focusoutline= -help {Highlight keyboard focus within the pane: boolean or inherit}}
            {-focuscolor= -help {Focus outline color or inherit}}
            {-focuswidth= -help {Nonnegative focus outline width in pixels or inherit}}
            {-border= -help {Show the outline: boolean or inherit}}
            {-borderwidth= -help {Nonnegative pixel width or inherit}}
            {-color= -help {Tk color or inherit}}
            {-relief= -help {Tk relief or inherit}}
        }]
        return [my ContentAppearance leaf $parsed]
    }
    method floating {args} {
        # Lists floating content or describes one floating window owned by this manager.
        #  id - Floating token returned by undock; omit to list tokens.
        #
        # Floating content is absent from [tree], [leaves] and [node]. Include floating in the state filter
        # of [locate] to find a token by widget. The actual widgets remain visible in [widgets].
        # The snapshot contains id, frame, title, geometry, state, and onclose. Tokens expire on docking or removal.
        # Returns: A list of floating tokens, or a dictionary describing one floating window.
        # Synopsis: ?id?
        argparse -pfirst -help {List floating tokens, or describe one owned floating window} {
            {id -optional -default {} -help {Floating token; omit or pass empty to list all}}
        }
        if {$id eq {}} {
            return [dict keys $Floating]
        }
        set frame [my FloatingFrame $id]
        return [dict create id $id frame $frame title [wm title $frame] geometry [wm geometry $frame]\
                        state [wm state $frame] onclose [dict get $Floating $id onclose]]
    }
    method split {args} {
        # Replaces a leaf with a split containing two new leaves.
        #  node - Identifier of the existing leaf to split.
        #  -orient orientation - Split orientation: horizontal or vertical; default horizontal.
        #  -ratio fraction - First child fraction, strictly between zero and one; default 0.5.
        #  -keep child - Child receiving the existing content: first or second; default first.
        #
        # The original leaf identifier becomes the split identifier, and both child leaves receive new identifiers.
        # The retained content frame and its widget descendants are reused without reparenting or recreation. The other
        # child starts with an empty frame. Existing pane proportions are captured before rebuilding the layout.
        #
        # Returns: The two new leaf identifiers in pane order.
        # Synopsis: node ?-orient orientation? ?-ratio fraction? ?-keep child?
        set opts [argparse -inline -pfirst -help {Turn a leaf into a two-child split, retaining its content in one\
                                                          child; return both new leaf IDs} {
            {node -help {Existing leaf to split}}
            {-orient= -default horizontal -enum {horizontal vertical} -help {Arrange children horizontally or\
                                                                                     vertically}}
            {-ratio= -default 0.5 -help {First child fraction, strictly between 0 and 1}}
            {-keep= -default first -enum {first second} -help {Child retaining the existing content frame}}
        }]
        set id [my Check [dict get $opts node] leaf]
        set fraction [my Fraction [dict get $opts ratio]]
        my ValidateOperation split $id [dict get $opts orient] [dict get $opts keep]
        set page [my NodePage $id]
        my CaptureAll [list $page]
        set old [my frame $id]
        set pw [my NewSplitWidget $id [dict get $opts orient]]
        if {[dict get $opts keep] eq {first}} {
            set first [my NewLeaf $id $old]
            set second [my NewLeaf $id]
        } else {
            set first [my NewLeaf $id]
            set second [my NewLeaf $id $old]
        }
        # Detach the old content before replacing its node record.
        my Detach $old [my parent $id]
        my RemovePanel $id
        dict set Nodes $id [dict create type split parent [my parent $id] widget $pw orient [dict get $opts orient]\
                                    proportions [list $fraction [expr {1.0-$fraction}]] children [list $first $second]]
        my Rebuild [list $page]
        set new [expr {[dict get $opts keep] eq {first} ? $second : $first}]
        my Changed split $new {} page $page node $id children [list $first $second]
        return [list $first $second]
    }
    method insert {args} {
        # Inserts an empty leaf beside an existing non-root node.
        #  node - Identifier of the leaf or split beside which to insert a sibling.
        #  -side side - Position of the new leaf relative to node: before or after; default after.
        #  -ratio fraction - Fraction of the target's share assigned to the new leaf; default 0.5.
        #
        # Both siblings share the target's parent. Other siblings retain their proportions.
        # Inserting beside the root raises an error; split the root first.
        #
        # Returns: The new leaf identifier.
        # Synopsis: node ?-side side? ?-ratio fraction?
        set opts [argparse -inline -pfirst -help {Insert an empty leaf beside a non-root node, sharing its parent\
                    and dividing its pane share} {
            {node -help {Non-root leaf or split serving as the insertion reference}}
            {-ratio= -default 0.5 -help {Fraction of the target share for the new leaf, strictly between 0 and 1}}
            {-side= -default after -enum {before after} -help {Insert before or after the reference node}}
        }]
        set id [my Check [dict get $opts node]]
        set parent [my parent $id]
        if {$parent eq {}} {
            return -code error {cannot insert beside root; split it first}
        }
        set fraction [my Fraction [dict get $opts ratio]]
        my ValidateOperation insert $id [dict get $opts side]
        set page [my NodePage $id]
        my CaptureAll [list $page]
        set at [lsearch -exact [dict get $Nodes $parent children] $id]
        set weight [lindex [dict get $Nodes $parent proportions] $at]
        if {$weight * min($fraction, 1.0-$fraction) == 0.0} {
            return -code error {insertion would give a pane zero weight}
        }
        set new [my NewLeaf $parent]
        my InsertSibling $new $id [expr {[dict get $opts side] eq {before}}] [list $fraction [expr {1.0-$fraction}]]
        my Rebuild [list $page]
        my Changed insert $new {} page $page target $id side [dict get $opts side]
        return $new
    }
    method move {args} {
        # Moves an existing leaf to an edge or sibling position without destroying its content.
        #  leaf - Existing source leaf identifier, retained by the move.
        #  -tab page - Place the leaf as the root of an empty page.
        #  -left target - Place before a target leaf or split in a horizontal split.
        #  -right target - Place after a target leaf or split in a horizontal split.
        #  -top target - Place before a target leaf or split in a vertical split.
        #  -bottom target - Place after a target leaf or split in a vertical split.
        #  -before target - Insert before a non-root leaf or split in its existing parent.
        #  -after target - Insert after a non-root leaf or split in its existing parent.
        #
        # Exactly one destination option is required. Edge destinations reuse the target parent when its orientation
        # matches. Otherwise the target leaf becomes a split, and its existing frame moves to a newly identified leaf,
        # following split's identifier semantics. A split target is instead wrapped in a newly identified split,
        # preserving the target subtree; normal collapse may subsequently promote its sole remaining child. A split
        # target may contain the source, including the root. The source identifier, frame, widget paths, and state
        # survive.
        #
        # Within one parent and orientation, panes are reordered with their existing weights. Other moves divide the
        # target share equally between the source and target; remaining source siblings retain relative proportions.
        # A source parent left with one child is collapsed after insertion. Moving to oneself or to an already adjacent
        # position does nothing. Argument errors are detected before changing layout or cancelling a deferred drag.
        # A successful structural move cancels deferred dragging and rebuilds geometry once, without nested updates.
        #
        # Returns: The unchanged source leaf identifier. Query parent, children, or tree for the resulting structure.
        # Synopsis: leaf -left|-right|-top|-bottom|-before|-after target | leaf -tab page
        set opts [argparse -inline -pfirst -help {Move an existing leaf without recreating its content; specify\
                                                          exactly one destination} {
            {leaf -help {Docked leaf identifier}}
            {-tab= -help {Move into an empty notebook page}}
            {-left= -help {Place to the left of the target leaf or split}}
            {-right= -help {Place to the right of the target leaf or split}}
            {-top= -help {Place above the target leaf or split}}
            {-bottom= -help {Place below the target leaf or split}}
            {-before= -help {Place before a non-root target in its current parent}}
            {-after= -help {Place after a non-root target in its current parent}}
        }]
        set source [my Check [dict get $opts leaf] leaf]
        set destinations {}
        foreach key {left right top bottom before after tab} {
            if {[dict exists $opts $key]} {
                lappend destinations $key
            }
        }
        if {[llength $destinations] != 1} {
            return -code error {move requires exactly one destination: -left, -right, -top, -bottom, -before, -after,\
                                        or -tab}
        }
        set oldpage [my NodePage $source]
        set where [lindex $destinations 0]
        set target [dict get $opts $where]
        if {$where eq {tab}} {
            my CheckEmptyTab $target
            set pages [list $oldpage $target]
            my ValidateOperation move $source tab $target
            my CancelDrag
            my CaptureAll $pages
            set parent [my parent $source]
            my Detach [my frame $source] $parent
            my DetachFromTree $source $parent
            dict set Nodes $source parent {}
            dict set Roots $target $source
            my CollapseParent $parent
            return [my FinishMove $pages $source $oldpage $target $where]
        }
        my Check $target
        set pages [lsort -unique [list $oldpage [my NodePage $target]]]
        # A self-drop is a no-op even for the sole root leaf.
        if {$source eq $target} {
            return $source
        }
        if {($where in {before after}) && ([my parent $target] eq {})} {
            return -code error {cannot move beside root; use an edge destination}
        }
        lassign [my Placement $Nodes $target $where] destination orient before wrap
        set oldParent [my parent $source]
        # Reordering siblings requires neither removal nor parent collapse. Preserve weights by node.
        if {!$wrap && $oldParent eq $destination} {
            set children [my children $oldParent]
            set from [lsearch -exact $children $source]
            set reordered [lreplace $children $from $from]
            set at [lsearch -exact $reordered $target]
            if {!$before} {
                incr at
            }
            set reordered [linsert $reordered $at $source]
            if {$reordered eq $children} {
                return $source
            }
            my ValidateOperation move $source $where $target
            my CancelDrag
            my CaptureAll $pages
            set weights [dict get $Nodes $oldParent proportions]
            set share [lindex $weights $from]
            set weights [linsert [lreplace $weights $from $from] $at $share]
            dict set Nodes $oldParent children $reordered
            dict set Nodes $oldParent proportions $weights
            return [my FinishMove $pages $source $oldpage $target $where]
        }
        my ValidateOperation move $source $where $target
        # Allocate any new native widget before detaching the source.
        if {$wrap} {
            lassign [my NewWrapper $target $orient] wrapper pw
        }
        my CancelDrag
        my CaptureAll $pages
        my Detach [my frame $source] $oldParent
        my DetachFromTree $source $oldParent
        if {$wrap} {
            if {$wrapper eq $target} {
                my Detach [my frame $target] $destination
            } else {
                my Detach [my widget $target] $destination
            }
            my WrapTarget $source $target $wrapper $pw $orient $before {0.5 0.5}
        } else {
            my InsertSibling $source $target $before
        }
        # Delay collapse until destination links are installed, including moves beside an ancestor.
        my CollapseParent $oldParent
        return [my FinishMove $pages $source $oldpage $target $where]
    }
    method proportions {args} {
        # Queries or sets all pane proportions of a split.
        #  node - Identifier of an existing split.
        #  weights - Optional list containing one finite positive weight per child, in pane order. Omit to query.
        #
        # Weights are normalized before storage. Setting cancels any active deferred drag and schedules geometry
        # application at idle. A query captures current sash positions when geometry is usable and no application is
        # pending; otherwise it returns the stored proportions.
        #
        # Returns: The normalized list of pane proportions.
        # Synopsis: node ?weights?
        set opts [argparse -inline -pfirst -help {Query or set normalized child proportions of a split} {
            {node -help {Split node identifier}}
            {weights -optional -help {One finite positive weight per child in pane order; omit to query}}
        }]
        set id [my Check [dict get $opts node] split]
        if {[dict exists $opts weights]} {
            set values [my Normalize [dict get $opts weights] [llength [my children $id]]]
            my SetProportions $id $values
        } else {
            my Capture $id
        }
        return [dict get $Nodes $id proportions]
    }
    method ratio {args} {
        # Queries or sets the first pane fraction of a two-child split.
        #  node - Identifier of a split with exactly two children.
        #  value - Optional finite first-pane fraction strictly between zero and one. Omit to query.
        #
        # Use proportions for splits with more children. Setting stores the fraction and its complement, cancels a
        # deferred drag, and schedules idle geometry application. Querying captures current geometry when possible,
        # using the same conditions as proportions.
        #
        # Returns: The stored first pane fraction.
        # Synopsis: node ?value?
        set opts [argparse -inline -pfirst -help {Query or set the first-child fraction of a two-child split; use\
                                                          proportions for larger splits} {
            {node -help {Split node with exactly two children}}
            {value -optional -help {First child fraction, strictly between 0 and 1; omit to query}}
        }]
        set id [my Check [dict get $opts node] split]
        if {[llength [my children $id]] != 2} {
            return -code error {ratio requires two children; use proportions for this split}
        }
        if {[dict exists $opts value]} {
            set fraction [my Fraction [dict get $opts value]]
            my SetProportions $id [list $fraction [expr {1.0-$fraction}]]
        } else {
            my Capture $id
        }
        return [lindex [dict get $Nodes $id proportions] 0]
    }
    method swap {args} {
        # Exchanges the content frames assigned to two leaves.
        #  a - First leaf identifier.
        #  b - Second leaf identifier.
        #
        # The leaves can belong to different splits and nesting levels. Their logical positions remain unchanged, while
        # complete content frames and their existing widget state move between those positions. Actual Tk parentage and
        # widget pathnames remain unchanged. Equal identifiers do nothing.
        #
        # Returns: Nothing.
        # Synopsis: a b
        argparse -pfirst -help {Exchange two leaves content frames without changing their logical positions} {
            {a -help {First docked leaf identifier}}
            {b -help {Second docked leaf identifier; equal identifiers make no changes}}
        }
        my Check $a leaf
        my Check $b leaf
        if {$a eq $b} {
            return
        }
        my ValidateOperation swap $a $b
        set pages [lsort -unique [list [my NodePage $a] [my NodePage $b]]]
        my CaptureAll $pages
        set fa [my frame $a]
        set fb [my frame $b]
        dict set Nodes $a widget $fb
        dict set Nodes $b widget $fa
        my Rebuild $pages
        my Changed swap {} {} leaves [list $a $b] frames [list $fa $fb] pages $pages
        return
    }
    method remove {args} {
        # Removes a docked subtree or destroys owned floating content.
        #  id - Docked node ID, floating token, or hidden frame to remove.
        #
        # Removing the root behaves like clear. Otherwise, the parent retains its remaining children with normalized
        # weights. If only one child remains, that child replaces the parent split. Surviving content is preserved.
        #
        # Returns: The surviving parent split, its promoted child, or new root. Empty when no root remains or
        # when removing floating content.
        # Synopsis: id
        argparse -pfirst -help {Remove a docked subtree or destroy owned floating content, subject to constraints} {
            {id -help {Docked node ID, floating token, or hidden frame to remove}}
        }
        if {[dict exists $Hidden $id]} {
            my ValidateOperation remove $id
            set page [dict get $Hidden $id page]
            destroy $id
            my Changed remove {} [list $id] page $page node $id
            return
        }
        if {[dict exists $Floating $id]} {
            my ValidateOperation remove $id
            set frame [my FloatingFrame $id]
            set page [dict get $Floating $id placement page]
            dict unset Floating $id
            destroy $frame
            my Changed remove {} [list $frame] page $page node $id
            return
        }
        my Check $id
        my ValidateOperation remove $id
        set page [my NodePage $id]
        set parent [my parent $id]
        if {$parent eq {}} {
            set removed [my Drop $id]
            set result [my VacateRoot $id]
        } else {
            my CaptureAll [list $page]
            set removed [my Drop $id]
            my DetachFromTree $id $parent
            set result [my CollapseParent $parent]
        }
        my Rebuild [list $page]
        my Changed remove [expr {$parent eq {} ? $result : {}}] $removed page $page node $id
        return $result
    }
    method retain {args} {
        # Keeps a node while removing its siblings and collapsing its parent.
        #  id - Existing node identifier to retain.
        #
        # Destroys all sibling subtrees and their content, then promotes the retained node in place of its immediate
        # parent. Only that parent level is collapsed. Retaining the root makes no changes.
        #
        # Returns: The retained node identifier.
        # Synopsis: id
        argparse -pfirst -help {Keep one node, remove its sibling subtrees, and collapse its immediate parent} {
            {id -help {Existing node to retain; retaining the root makes no changes}}
        }
        my Check $id
        set parent [my parent $id]
        if {$parent eq {}} {
            return $id
        }
        my ValidateOperation retain $id
        set page [my NodePage $id]
        my CaptureAll [list $page]
        set removed {}
        foreach sibling [my children $parent] {
            if {$sibling ne $id} {
                lappend removed {*}[my Drop $sibling]
            }
        }
        my Promote $parent $id
        my Rebuild [list $page]
        my Changed retain {} $removed page $page node $id
        return $id
    }
    method clear {args} {
        # Clears the selected page, retaining floating content. Pages created with -empty return to zero leaves.
        #
        # Returns: The new root leaf identifier, or empty for a page created with -empty.
        # Synopsis: {}
        argparse -pfirst -help {Clear the selected layout tree and retain floating content} {}
        set old [my root]
        if {$old eq {}} {
            return {}
        }
        my ValidateOperation clear
        set page [my ActivePage]
        set removed [my Drop $old]
        set root [my VacateRoot $old]
        my Rebuild [list $page]
        my Changed clear $root $removed page $page
        return $root
    }
    method undock {args} {
        # Removes a leaf from the layout and promotes its retained content to a floating window.
        #  leaf - Existing docked leaf identifier.
        #  -title title - Window title; default splitlayout.
        #  -geometry geometry - Optional Tk window geometry; defaults to the current content size and screen position.
        #  -onclose action - Window close action: dock or destroy; default dock.
        #
        # Content widgets and their pathnames survive. The former leaf identifier expires and single-child parents
        # collapse. Undocking the sole root leaves either zero leaves or the ordinary placeholder.
        # The floating frame keeps its actual parent, so destroying the hull also destroys its floating windows.
        # Returns: An opaque floating token, accepted by dock, floating, frame, and remove.
        # Synopsis: leaf ?-title title? ?-geometry geometry? ?-onclose action?
        set opts [argparse -inline -pfirst -help {Move managed leaf content into a floating window and return its\
                                                          floating token} {
            {leaf -help {Docked leaf identifier}}
            {-title= -default splitlayout -help {Native floating-window title}}
            {-geometry= -help {Tk window geometry; omit to use the current content size and position}}
            {-onclose= -default dock -enum {dock destroy} -help {Action for native window close; the header delete\
                                                                         button follows -closeaction}}
        }]
        set id [my Check [dict get $opts leaf] leaf]
        set frame [my frame $id]
        set parent [my parent $id]
        my ValidateOperation undock $id
        set geometry [dict getdef $opts geometry [my FloatingGeometry $frame]]
        my CancelDrag
        set page [my NodePage $id]
        my CaptureAll [list $page]
        set placement [my RememberPlacement $id]
        my Detach $frame $parent
        # Do not mutate the tree until the platform has accepted promotion and the window options.
        if {[catch {
            set token [my MakeFloating $frame $placement [dict get $opts title] $geometry [dict get $opts onclose]]
        } message options]} {
            if {[winfo exists $frame] && ([winfo toplevel $frame] eq $frame)} {
                wm forget $frame
            }
            my Rebuild [list $page]
            return -options $options $message
        }
        my ReleaseLeaf $id $parent $page
        my SetFloatingState $frame normal
        my RefreshNestedOwners $frame
        my Changed undock {} {} page $page leaf $id frame $frame token $token
        return $token
    }
    method dock {args} {
        # Returns owned floating content to a new leaf in the docked layout.
        #  floating - Token returned by this manager's undock command.
        #  -left target - Dock to the left of a leaf or split.
        #  -right target - Dock to the right of a leaf or split.
        #  -tab page - Dock as the root of an empty notebook page.
        #  -top target - Dock above a leaf or split.
        #  -bottom target - Dock below a leaf or split.
        #  -before target - Dock before a non-root node in its existing parent.
        #  -after target - Dock after a non-root node in its existing parent.
        #
        # At most one destination is allowed. With no destination, tries the saved sibling positions in the original
        # orientation, then replaces an untouched root placeholder or docks to the right of the current root. Returning
        # to the original split or beside its promoted sibling restores the saved share. Explicit destinations follow
        # move semantics: reuse a matching parent, convert a leaf target to a split, or wrap a split target in a new
        # split.  The floating token expires; all content widgets retain their pathnames and state. Arbitrary windows
        # and other managers' tokens are rejected. Custom toplevel bindtags are adjusted; literal paths in scripts are
        # not.
        # Returns: The new docked leaf identifier.
        # Synopsis: floating ?-left target|-right target|-top target|-bottom target|-before target|-after target|-tab
        # page?
        set opts [argparse -inline -pfirst -help {Dock owned floating content and return its new leaf ID; omit\
                                                          destination to restore the remembered position} {
            {floating -help {Owned floating token returned by undock}}
            {-tab= -help {Dock into an empty notebook page}}
            {-left= -help {Place to the left of the target leaf or split}}
            {-right= -help {Place to the right of the target leaf or split}}
            {-top= -help {Place above the target leaf or split}}
            {-bottom= -help {Place below the target leaf or split}}
            {-before= -help {Place before a non-root target in its current parent}}
            {-after= -help {Place after a non-root target in its current parent}}
        }]
        set token [dict get $opts floating]
        my FloatingFrame $token
        return [my RestoreContent $token $opts [dict get $Floating $token placement] 1]
    }
    method hidden {args} {
        # Lists the retained content frames hidden by this manager.
        # Returns: A list of frame pathnames accepted by show and remove.
        # Synopsis: {}
        argparse -pfirst -help {List hidden content frames} {}
        return [dict keys $Hidden]
    }
    method hide {args} {
        # Unmaps a leaf or floating window and retains its application widgets.
        #  id - Docked leaf ID, floating token, or already hidden frame.
        # The leaf ID or floating token expires. The frame pathname remains valid. Hiding a floating
        # pane saves its window settings for [show].
        # Returns: The retained frame pathname for use with show.
        # Synopsis: id
        argparse -pfirst -help {Hide content and return its retained frame pathname} {
            {id -help {Docked leaf ID, floating token, or already hidden frame}}
        }
        set frame [my frame $id]
        if {[dict exists $Hidden $id]} {
            return $id
        }
        my ValidateOperation hide $id
        my CancelDrag
        if {[dict exists $Floating $id]} {
            set placement [dict get $Floating $id placement]
            dict set placement window [dict remove [my floating $id] id frame]
            my UnmanageFloating $id $frame
            dict unset Floating $id
        } else {
            set page [my NodePage $id]
            my CaptureAll [list $page]
            set placement [my RememberPlacement $id]
            set parent [my parent $id]
            my Detach $frame $parent
            my ReleaseLeaf $id $parent $page
        }
        dict set Hidden $frame $placement
        my Changed hide {} {} page [dict get $placement page] node $id frame $frame
        return $frame
    }
    method show {args} {
        # Restores a hidden pane in its previous state or in the requested state.
        #  frame - Retained content frame returned by [hide] or listed by [hidden].
        #  -state state - Force docked or floating. Omit to restore the state at hiding.
        #
        # Docking uses the remembered placement and share. A floating window keeps its docking anchors
        # and reuses any saved title, geometry and native close policy. A refused show leaves the frame hidden.
        # Returns: A new docked leaf ID or a new floating token.
        # Synopsis: frame ?-state docked|floating?
        set opts [argparse -inline -pfirst -help {Restore a hidden content frame and return its leaf ID or floating token} {
            {frame -help {Hidden content frame pathname}}
            {-state= -enum {docked floating} -help {Override the remembered docked or floating state}}
        }]
        set frame [dict get $opts frame]
        if {![dict exists $Hidden $frame]} {
            return -code error "unknown hidden content '$frame'"
        }
        set placement [dict get $Hidden $frame]
        set wasFloating [dict exists $placement window]
        set state [dict getdef $opts state [expr {$wasFloating ? {floating} : {docked}}]]
        if {$state eq {docked}} {
            return [my RestoreContent $frame {} $placement 0]
        }
        if {$wasFloating} {
            set window [dict get $placement window]
            dict unset placement window
        } else {
            if {[my constraints $frame -noundock]} {
                my ConstraintError $frame -noundock {undocking is disabled}
            }
            set window [dict create title splitlayout geometry [my FloatingGeometry $frame] onclose dock state normal]
        }
        return [my ShowFloating $frame $placement $window]
    }

    ### Detached content management
    method ShowFloating {frame placement window} {
        # Promotes hidden content directly, retaining its docking placement if promotion fails.
        #  frame - Hidden content frame.
        #  placement - Remembered return page, anchors and share.
        #  window - Native window settings to apply.
        # Returns: New floating token.
        my CancelDrag
        set page [dict get $placement page]
        set state [expr {[dict get $window state] eq {zoomed} ? {zoomed} : {normal}}]
        try {
            set token [my MakeFloating $frame $placement [dict get $window title] [dict get $window geometry]\
                               [dict get $window onclose]]
            my SetFloatingState $frame $state
        } on error {message options} {
            if {[info exists token]} {
                my UnmanageFloating $token $frame
                dict unset Floating $token
            } elseif {[winfo exists $frame] && [winfo toplevel $frame] eq $frame} {
                wm forget $frame
            }
            return -options $options $message
        }
        dict unset Hidden $frame
        my RefreshMinimums
        my RefreshNestedOwners $frame
        my Changed show {} {} oldpage $page page $page leaf {} frame $frame token $token
        return $token
    }
    method ReleaseLeaf {id parent page} {
        # Removes an already detached leaf from the tree and promotes a sole survivor.
        my ForgetNode $id
        my DetachFromTree $id $parent
        my CollapseParent $parent
        my Rebuild [list $page]
        my RefreshMinimums
    }
    method FinishMove {pages source oldpage target side} {
        # Rebuilds the affected pages and publishes the completed move.
        #  pages - Pages affected by the move.
        #  source - Moved leaf ID.
        #  oldpage - Previous page of the leaf.
        #  target - Destination node or page.
        #  side - Destination option name.
        #
        # Returns: The moved leaf ID.
        my Rebuild $pages
        my Changed move {} {} leaf $source frame [my frame $source] oldpage $oldpage page [my NodePage $source]\
                target $target side $side
        return $source
    }
    method DetachFromTree {id parent} {
        # Unlink a node and redistribute its share. Moves finish inserting it before collapsing the old parent.
        if {$parent eq {}} {
            my VacateRoot $id 1
        } else {
            set at [my UnlinkChild Nodes $parent $id]
            set weights [lreplace [dict get $Nodes $parent proportions] $at $at]
            dict set Nodes $parent proportions [my Normalize $weights [llength [dict get $Nodes $parent children]]]
        }
    }
    method UnmanageFloating {token frame} {
        # Releases native window management and restores the content's original binding tags.
        # Remove only our watcher; application binding tags remain intact.
        set watcher [lsearch -exact [bindtags $frame] ${Tag}Floating]
        set watched [bindtags $frame]
        if {$watcher >= 0} {
            bindtags $frame [lreplace $watched $watcher $watcher]
        }
        if {[bindtags $frame] eq [list $frame [winfo class $frame] all]} {
            bindtags $frame {}
        }
        my RemoveFloatingGrip $token
        set tags [my BindingSnapshot $frame]
        if {[catch {wm forget $frame} message options]} {
            bindtags $frame $watched
            my SyncFloatingGrip $token
            return -options $options $message
        }
        my RetargetBindings $tags $frame [winfo toplevel $W] [dict get $Floating $token bindings]
        if {[dict exists $Floating $token savedhighlight]} {
            $frame configure {*}[dict get $Floating $token savedhighlight]
        }
        if {[dict exists $Floating $token leafbackground]} {
            $frame configure -background [dict get $Floating $token leafbackground]
        }
    }
    method RestoreContent {token opts placement floating} {
        # Reattaches a floating or hidden frame after validating the complete destination.
        set frame [my frame $token]
        lassign [my DockDestination $token $opts] side target replace division
        my ValidateOperation dock $token $side $target $replace
        if {($side eq {tab}) || $replace} {
            # Filling an empty page or replacing its root creates no split.
            set parent {}
            set wrap 0
        } else {
            lassign [my Placement $Nodes $target $side] parent orient before wrap
        }
        if {$wrap} {
            lassign [my NewWrapper $target $orient] wrapper pw
        }
        my CancelDrag
        set page [expr {$side eq {tab} ? $target : [my NodePage $target]}]
        my CaptureAll [list $page]
        if {$floating} {
            if {[catch {my UnmanageFloating $token $frame} message options]} {
                if {$wrap} {
                    destroy $pw
                }
                return -options $options $message
            }
            dict unset Floating $token
        } else {
            dict unset Hidden $token
        }
        set restoreParent [expr {($division ne {}) && ($parent eq [dict get $placement parent])}]
        if {$division eq {}} {
            set division {0.5 0.5}
        }
        set source [my NewLeaf $parent $frame]
        if {$side eq {tab}} {
            dict set Roots $target $source
        } elseif {$replace} {
            my Drop $target
            my ReplaceRoot $target $source
        } elseif {$wrap} {
            my WrapTarget $source $target $wrapper $pw $orient $before $division
        } else {
            my InsertSibling $source $target $before $division $restoreParent
        }
        # A transfer changes the home page's close button even though its tree stays intact.
        if {$Book ne {}} {
            dict set DirtyTabClose [dict get $placement page] 1
        }
        my Rebuild [list $page]
        my RefreshNestedOwners $frame
        my Changed [expr {$floating ? {dock} : {show}}] {} {} oldpage [dict get $placement page] page $page\
                leaf $source frame $frame token $token
        return $source
    }

    ### Layout serialization
    method CheckSavedId {id serial} {
        # Checks an allocated logical ID, including expired IDs used as docking anchors.
        #  id - Saved node ID.
        #  serial - Highest allocated serial number.
        if {![regexp {^n([1-9][0-9]*)$} $id -> number] || ($number > $serial)} {
            return -code error "invalid saved node ID '$id'"
        }
    }
    method CheckSavedRules {rules content} {
        # Validates sparse node or frame constraints without changing the live model.
        #  rules - Explicit constraint values.
        #  content - True for rules that follow a frame.
        dict for {key value} $rules {
            if {$content && $key eq {-lockedside}} {
                my CheckLockedSides $value {invalid saved lock side '%s'}
            } elseif {($key in {-nodestroy -noresize}) || ($content && $key in {-nomove -nohide -noundock -locked})} {
                if {![string is boolean -strict $value]} {
                    return -code error "invalid saved boolean for $key"
                }
            } elseif {!$content && ($key in {-minleaves -maxleaves -maxdepth})} {
                if {[catch {my CheckConstraintLimit $key $value}]} {
                    return -code error "invalid saved limit for $key"
                }
            } else {
                return -code error "unexpected saved constraint '$key'"
            }
        }
    }
    method CheckSnapshot {data} {
        # Validates the version, complete forest, frame ownership, placements and settings before allocation.
        #  data - Serialized layout dictionary.
        # Returns: Logical parent of each reachable node.
        if {[dict get $data version] ne {1}} {
            return -code error {unsupported splitlayout snapshot version}
        }
        set serial [dict get $data serial]
        if {![string is entier -strict $serial] || ($serial < 0)} {
            return -code error {invalid snapshot serial}
        }
        set nodes [dict get $data nodes]
        set panes [dict get $data panes]
        set pages {}
        set todo {}
        set selected [dict get $data selected]
        foreach record [dict get $data pages] {
            set page [dict get $record page]
            set root [dict get $record root]
            set empty [dict get $record empty]
            if {($page eq {}) || [dict exists $pages $page] || ![string is boolean -strict $empty] ||\
                        (!$empty && $root eq {})} {
                return -code error {invalid snapshot page}
            }
            if {$selected ne {}} {
                dict get $record title
            }
            dict set pages $page $root
            if {$root ne {}} {
                lappend todo [list $root {}]
            }
        }
        if {$selected eq {} ? [dict size $pages] != 1 : ![dict exists $pages $selected]} {
            return -code error {invalid snapshot page selection}
        }
        set parents {}
        set docked {}
        while {[llength $todo]} {
            lassign [lpop todo end] id parent
            my CheckSavedId $id $serial
            if {[dict exists $parents $id]} {
                return -code error "duplicate or cyclic saved node '$id'"
            }
            dict set parents $id $parent
            set node [dict get $nodes $id]
            switch -- [dict get $node type] {
                leaf {
                    set frame [dict get $node frame]
                    if {[dict exists $docked $frame] || ([dict get $panes $frame state] ne {docked})} {
                        return -code error "invalid docked frame '$frame'"
                    }
                    dict set docked $frame 1
                }
                split {
                    set children [dict get $node children]
                    if {([llength $children] < 2) || [dict get $node orient] ni {horizontal vertical}} {
                        return -code error "invalid saved split '$id'"
                    }
                    my Normalize [dict get $node proportions] [llength $children]
                    foreach child $children {
                        lappend todo [list $child $id]
                    }
                }
                default {
                    return -code error "invalid type for node '$id'"
                }
            }
        }
        if {[dict size $parents] != [dict size $nodes]} {
            return -code error {unreachable snapshot nodes}
        }
        set initial [dict get $data initial]
        if {($initial ne {}) && ($selected ne {} || $initial ni [dict values $pages] ||\
                                         [dict get $nodes $initial type] ne {leaf})} {
            return -code error {invalid initial node}
        }
        foreach id [dict get $data vacancies] {
            if {($id ni [dict values $pages]) || ($id eq {}) || ([dict get $nodes $id type] ne {leaf})} {
                return -code error "invalid saved vacancy '$id'"
            }
        }
        set rules [dict get $data rules]
        dict for {id options} $rules {
            if {![dict exists $nodes $id]} {
                return -code error "unknown constraint node '$id'"
            }
            my CheckSavedRules $options 0
        }
        my ValidateLimits $nodes $rules {}
        dict for {frame pane} $panes {
            if {$frame eq {}} {
                return -code error {missing saved frame path}
            }
            foreach group {header leaf} {
                dict for {key value} [dict getdef $pane $group {}] {
                    if {($group ne {header}) || ($key ne {-title})} {
                        my AppearanceValue ${group}opts $key $value
                    }
                }
            }
            my CheckSavedRules [dict getdef $pane rules {}] 1
            if {[dict exists $pane minimum]} {
                set size [dict get $pane minimum]
                if {[llength $size] != 2} {
                    return -code error {invalid saved minimum size}
                }
                foreach n $size {
                    if {![string is entier -strict $n] || ($n < 0) || ($n > 2147483647)} {
                        return -code error {invalid saved minimum size}
                    }
                }
            }
            set state [dict get $pane state]
            if {($state eq {docked}) && [dict exists $docked $frame]} {
                continue
            }
            if {$state ni {floating hidden}} {
                return -code error "invalid state for saved frame '$frame'"
            }
            set placement [dict get $pane placement]
            set parent [dict get $placement parent]
            set anchors [dict get $placement anchors]
            if {![dict exists $pages [dict get $placement page]]} {
                return -code error {unknown docking page}
            }
            if {$parent ne {}} {
                my CheckSavedId $parent $serial
                set grand [dict get $placement grandparent]
                if {$grand ne {}} {
                    my CheckSavedId $grand $serial
                }
                my Normalize [dict get $placement division] 2
            } elseif {[llength $anchors] || [dict exists $placement division]} {
                return -code error {root placement cannot have sibling anchors or a division}
            }
            foreach anchor $anchors {
                lassign $anchor id side
                my CheckSavedId $id $serial
                if {([llength $anchor] != 2) || ($side ni {left right top bottom})} {
                    return -code error {invalid docking anchor}
                }
            }
            if {$state eq {floating} || [dict exists $pane window]} {
                set win [dict get $pane window]
                dict get $win title
                if {([dict get $win onclose] ni {dock destroy}) ||\
                            ([dict get $win state] ni {normal iconic withdrawn zoomed}) ||\
                            ![regexp {^[0-9]+x[0-9]+[+-]-?[0-9]+[+-]-?[0-9]+$} [dict get $win geometry]]} {
                    return -code error {invalid floating window description}
                }
            }
        }
        return $parents
    }
    method InstallSnapshot {data parents pageMapVar} {
        # Constructs widgets using local paths and rewrites saved page and frame references.
        #  data - Validated snapshot.
        #  parents - Parent node IDs derived from the page trees.
        #  pageMapVar - Output mapping from saved to new page paths.
        # Returns: Saved frame to new frame dictionary.
        upvar 1 $pageMapVar pageMap
        set pageMap {}
        set selected [dict get $data selected]
        if {$selected ne {}} {
            my NewNotebook
        }
        foreach record [dict get $data pages] {
            set page $W
            if {$Book ne {}} {
                set page [my NewPage [dict get $record title]]
            }
            dict set pageMap [dict get $record page] $page
            dict set Roots $page [dict get $record root]
            if {[dict get $record empty]} {
                dict set AllowEmptyPages $page 1
            }
        }
        classvariable PaneFields
        set frames {}
        dict for {old pane} [dict get $data panes] {
            set frame [my NewContentFrame [incr Serial]]
            dict set frames $old $frame
            dict for {key table} $PaneFields {
                if {[dict exists $pane $key]} {
                    dict set $table $frame [dict get $pane $key]
                }
            }
            if {[dict exists $pane leaf -background]} {
                $frame configure -background [dict get $pane leaf -background]
            }
        }
        dict for {id node} [dict get $data nodes] {
            set parent [dict get $parents $id]
            if {[dict get $node type] eq {leaf}} {
                set record [dict create type leaf widget [dict get $frames [dict get $node frame]]]
            } else {
                set orient [dict get $node orient]
                set children [dict get $node children]
                set record [dict create type split widget [my NewSplitWidget $id $orient] orient $orient\
                                    children $children\
                                    proportions [my Normalize [dict get $node proportions] [llength $children]]]
            }
            dict set record parent $parent
            dict set Nodes $id $record
        }
        set NodeRules [dict get $data rules]
        set InitialLeaf [dict get $data initial]
        foreach id [dict get $data vacancies] {
            dict set Vacancies $id 1
        }
        dict for {old pane} [dict get $data panes] {
            set state [dict get $pane state]
            if {$state eq {docked}} {
                continue
            }
            set frame [dict get $frames $old]
            set placement [dict remove [dict get $pane placement] window]
            dict set placement page [dict get $pageMap [dict get $placement page]]
            if {[dict exists $placement division]} {
                dict set placement division [my Normalize [dict get $placement division] 2]
            }
            if {$state eq {hidden}} {
                if {[dict exists $pane window]} {
                    dict set placement window [dict get $pane window]
                }
                dict set Hidden $frame $placement
            } else {
                set win [dict get $pane window]
                my MakeFloating $frame $placement [dict get $win title] [dict get $win geometry] [dict get $win onclose]
                my SetFloatingState $frame [dict get $win state]
            }
        }
        if {$Book ne {}} {
            set LastSelected [dict get $pageMap $selected]
            $Book select $LastSelected
            if {$TabManagement eq {independent}} {
                my ShowPage $LastSelected
            }
        }
        my Rebuild
        my SyncTabClose
        my RefreshMinimums
        return $frames
    }

    ### Common private methods
    method Changed {operation added removed args} {
        # Publishes a committed layout edit on the manager widget.
        #  operation - Name of the edit.
        #  added - Leaf IDs whose content frames were created by the edit.
        #  removed - Pathnames of destroyed content frames.
        #  args - Operation-specific key/value pairs.
        set records {}
        foreach leaf $added {
            lappend records [dict create leaf $leaf frame [my frame $leaf]]
        }
        set change [dict create operation $operation added $records removed $removed {*}$args]
        event generate $W <<SplitlayoutChanged>> -data $change
    }
    method NotifySelection {} {
        # Publishes a page transition once, including entry to or exit from notebook mode.
        set page [expr {$Book eq {} ? {} : [$Book select]}]
        if {($TabManagement eq {independent}) && ($page ne {})} {
            my ShowPage $page
        }
        if {$page ne $LastSelected} {
            set old $LastSelected
            set LastSelected $page
            event generate $W <<SplitlayoutTabSelected>> -data [dict create oldpage $old page $page]
        }
    }
    method ValidateTitle {kind id old title} {
        # Checks a proposed tab or pane title before changing the model.
        #  kind - tab or pane.
        #  id - Page pathname or content identifier.
        #  old - Committed title.
        #  title - Proposed title.
        if {$kind eq {tab}} {
            set prefix $TabRenameValCommand
        } else {
            set prefix $PaneRenameValCommand
        }
        if {![llength $prefix]} {
            return 1
        }
        set result [uplevel #0 [list {*}$prefix $W $id $old $title]]
        if {![string is boolean -strict $result]} {
            return -code error "-${kind}renamevalcommand must return a boolean"
        }
        return $result
    }
    method SetTabTitle {page title} {
        # Commits a new title from the command or inline editor.
        #  page - Notebook page.
        #  title - New label text.
        #
        # Returns: The resulting title.
        set old [$Book tab $page -text]
        if {($old ne $title) && ![my ValidateTitle tab $page $old $title]} {
            return $old
        }
        if {$EditTab eq $page} {
            my FinishTitleEdit 0
        }
        if {$old ne $title} {
            $Book tab $page -text $title
            my ScheduleTabAdd
            my Changed tabtitle {} {} page $page oldtitle $old title $title
        }
        return $title
    }
    method InitialLeafUnused {root} {
        # Only the pristine default leaf can be discarded on adoption.
        if {($root ne $InitialLeaf) || ($root eq {}) || ([my type $root] ne {leaf})} {
            return 0
        }
        set frame [my frame $root]
        return [expr {![llength [winfo children $frame]] && ![llength [pack slaves $frame]] &&\
                              ![llength [grid slaves $frame]] && ![llength [place slaves $frame]] &&\
                              ![dict exists $HeaderOptions $frame] && ![dict exists $LeafOptions $frame] &&\
                              ![dict exists $ContentRules $frame] && ![dict exists $NodeRules $root] &&\
                              ![dict exists $Minimums $frame]}]
    }
    method AdoptPlainLayout {page empty} {
        # Transfers the hull's root and detached placements to the first notebook page.
        #  page - First notebook page.
        #  empty - Whether the new page permits an empty root.
        #
        # Returns: Paths of discarded content frames.
        set removed {}
        set root [dict get $Roots $W]
        if {[dict exists $AllowEmptyPages $W]} {
            set empty 1
            dict unset AllowEmptyPages $W
        } elseif {$empty && [my InitialLeafUnused $root]} {
            set removed [my Drop $root]
            dict unset Vacancies $root
            set root {}
        }
        unset InitialLeaf
        dict unset Roots $W
        dict set Roots $page $root
        if {$empty} {
            dict set AllowEmptyPages $page 1
        }
        foreach token [dict keys $Floating] {
            dict set Floating $token placement page $page
        }
        foreach frame [dict keys $Hidden] {
            dict set Hidden $frame page $page
        }
        return $removed
    }
    method RestorePlainLayout {} {
        # Removing the last page leaves the plain hull ready to receive content.
        destroy $Book
        destroy $W.tabViewport
        set Book {}
        set InitialLeaf {}
        dict set Roots $W {}
        dict set AllowEmptyPages $W 1
    }
    method NewNotebook {} {
        # Creates the page container and installs the manager's notebook bindings.
        set Book [ttk::notebook $W.notebook]
        if {$TabManagement eq {independent}} {
            # Cover the native page area continuously, including while Tk switches placeholders.
            ::frame $Book.body -background [my HullBackground] -borderwidth 0 -highlightthickness 0
            bindtags $Book.body [linsert [bindtags $Book.body] 0 ${Tag}TabDrag]
        }
        my SetTabViewport
        my BindNotebook
    }
    method NewPage {title} {
        # Creates an empty notebook page and installs its tab drag bindings.
        #  title - Displayed tab label.
        # Returns: Page pathname.
        set page [::frame $Book.page[incr Serial] -background [my HullBackground] -borderwidth 0\
                          -highlightthickness 0 -relief flat]
        bindtags $page [linsert [bindtags $page] 0 ${Tag}TabDrag]
        bind $page <Map> [namespace code {my ScheduleTabAdd}]
        pack propagate $page 0
        if {$TabManagement eq {independent}} {
            set body [my PageBody $page]
            ::frame $body -background [my HullBackground] -borderwidth 0 -highlightthickness 0 -relief flat
            pack propagate $body 0
            bindtags $body [linsert [bindtags $body] 0 ${Tag}TabDrag]
            bind $page <Map> +[namespace code [list my FitPageViewport $page]]
            bind $page <Configure> [namespace code [list my FitPageViewport $page]]
            raise $Book.body $page
        }
        $Book add $page -text $title
        return $page
    }
    method PageBody {page} {
        # Returns the private frame that holds a pane tree, or the original container in native mode.
        #  page - Public notebook page pathname or the plain manager hull.
        if {($TabManagement eq {independent}) && ($page ne $W)} {
            return $Book.body.[winfo name $page]
        }
        return $page
    }
    method FitPageViewport {page} {
        # Fit the persistent viewport to the native page rectangle. This includes theme margins,
        # strip position and scrolling offsets. Only the selected tree is placed in the viewport.
        #  page - Native page that just mapped or changed geometry.
        if {$Closing || ![winfo ismapped $page] || ([$Book select] ne $page)} {
            return
        }
        set view $Book.body
        place $view -bordermode ignore -x [winfo x $page] -y [winfo y $page]\
                -width [winfo width $page] -height [winfo height $page]
    }
    method ShowPage {page} {
        # Switch pane trees after native selection. Leave the viewport mapped during the transition.
        #  page - Selected tab identifier.
        set body [my PageBody $page]
        set current [lindex [place slaves $Book.body] 0]
        if {$current eq $body} {
            return
        }
        if {$current ne {}} {
            place forget $current
        }
        place $body -relwidth 1 -relheight 1
    }
    method BindNotebook {} {
        # Label gestures start only on the notebook. Pane drags have their own bindings and state.
        bind $Book <<ThemeChanged>> [namespace code {my SyncTabClose 1}]
        bind $Book <ButtonPress-1> [namespace code {my TabOrderPress %X %Y}]
        bind $Book <Double-ButtonPress-1> [namespace code {my TabDoublePress %x %y %X %Y}]
        bind $Book <Escape> [namespace code {my CancelTabOrder}]
        bind $Book <FocusOut> [namespace code {
            if {[focus -displayof $Book] ne $Book} {
                my CancelTabOrder
            }
        }]
        bind $Book <Unmap> [namespace code {
            my CancelTabOrder
            my FinishTabEdit 1
        }]
        bind $Book <Configure> [namespace code {
            my FinishTabEdit 1
            my ScheduleTabAdd
        }]
        bind $Book <<NotebookTabChanged>> [namespace code {
            set RevealTab [$Book select]
            my ScheduleTabAdd
            my NotifySelection
        }]
        bind ${Tag}TabDrag <B1-Motion> [namespace code {
            if {$TabOrder ne {}} {
                my TabOrderMotion %X %Y
            } else {
                my DockMotion %X %Y
            }
        }]
        bind ${Tag}TabDrag <ButtonRelease-1> [namespace code {
            if {$TabOrder ne {}} {
                my TabOrderRelease %X %Y
            } else {
                my DockRelease %X %Y
            }
        }]
        bind ${Tag}TabDrag <Escape> [namespace code {my DockEscape}]
        bind ${Tag}TabDrag <FocusOut> [namespace code {my TabFocusOut %W}]
        bindtags $Book [linsert [bindtags $Book] 0 ${Tag}TabDrag]
    }
    method DetachedByPage {pages} {
        # Collect detached IDs and frames for all requested pages in one pass.
        set result {}
        foreach page $pages {
            dict set result $page {}
        }
        dict for {frame placement} $Hidden {
            set page [dict get $placement page]
            if {[dict exists $result $page]} {
                dict set result $page $frame $frame
            }
        }
        dict for {token data} $Floating {
            set page [dict get $data placement page]
            if {[dict exists $result $page]} {
                dict set result $page $token [dict get $data frame]
            }
        }
        return $result
    }
    method CheckTabDeletion {tab detached} {
        # Deleting an entire root has no surviving ancestor whose subtree limits could change.
        if {![dict size $NodeRules] && ![dict size $ContentRules]} {
            return
        }
        dict for {id data} [my PageNodes [list $tab]] {
            my CheckDestroy $id [dict get $data type] [dict get $data widget]
        }
        dict for {id frame} $detached {
            set kind [expr {[dict exists $Hidden $id] ? {hidden} : {floating}}]
            my CheckDestroy $id $kind $frame
        }
    }
    method TabAddWidget {{refresh 0}} {
        # Creates the tab-add button and reuses it during geometry changes.
        #  refresh - Reapply style and image settings even when the button already exists.
        #
        # Returns: Button pathname.
        set button $W.tabAdd
        if {![winfo exists $button]} {
            # A short, symmetric image stays centered even when the tab is shorter than a line of text.
            ttk::button $button -style SplitlayoutTabAdd.Toolbutton -width 2 -compound text -padding 1\
                    -command [namespace code {my InvokeTabAdd}]
            bind $button <Destroy> [namespace code {
                if {!$Closing && [dict exists $Icons tabadd]} {
                    image delete [lindex [dict get $Icons tabadd] 0]
                    dict unset Icons tabadd
                }
            }]
            bind $button <<ThemeChanged>> [namespace code {
                my StyleTabAdd %W
                my ScheduleTabAdd
            }]
            set refresh 1
        }
        if {$refresh || [catch {image type [lindex [$button cget -image] 0]}]} {
            my StyleTabAdd $button
        }
        return $button
    }
    method StyleTabAdd {button {imageKey tabadd}} {
        # Centers the SVG on the whole button face and refreshes it for the current theme.
        set style [$button cget -style]
        set layout [concat [ttk::style layout Toolbutton] {image -sticky {}}]
        if {[ttk::style layout $style] ne $layout} {
            ttk::style layout $style $layout
        }
        set spec [list [my ButtonImage $imageKey]]
        if {[$button cget -image] ne $spec} {
            $button configure -image $spec
        }
    }
    method InvokeTabAdd {} {
        # Runs the application tab-add command or creates and selects an empty page.
        #
        # Returns: Callback result or selected page.
        if {[llength $TabAddCommand]} {
            return [uplevel #0 [list {*}$TabAddCommand $W]]
        }
        set titles {}
        foreach tab [my tabs] {
            dict set titles [$Book tab $tab -text] 1
        }
        set n 1
        while {[dict exists $titles "Tab $n"]} {
            incr n
        }
        return [my selecttab [my addtab "Tab $n" -empty]]
    }
    method ScheduleTabAdd {} {
        # Schedules one idle callback to reposition the tab-add button.
        if {!$Closing} {
            after cancel $TabAddIdle
            set TabAddIdle [after idle [namespace code {my PlaceTabAdd}]]
        }
    }
    method RefreshTabStrip {} {
        # Reapply tab geometry and reveal the selection after a strip option changes.
        if {$Book ne {}} {
            my FinishTabEdit 1
            my CancelDrag
            my SetTabViewport
            my SyncTabClose
        } elseif {[dict size $Roots]} {
            my ScheduleTabAdd
        }
    }
    method TabAngle {} {
        # Return the heading angle in counterclockwise degrees. Top and bottom always read horizontally.
        if {!$TabRotate} {
            return 0
        }
        return [dict get {top 0 bottom 0 left 90 right 270} $TabPosition]
    }
    method TabControlSize {controls} {
        # Return group width, group height and the common square side in pixels.
        #  controls - Visible add and scroll buttons in display order.
        if {![llength $controls]} {
            return {0 0 0}
        }
        set vertical [expr {$TabPosition in {left right}}]
        set side 22
        if {!$vertical && ($Book ne {})} {
            set side [expr {max($side,$TabRowHeight)}]
        }
        foreach button $controls {
            set image [lindex [$button cget -image] 0]
            set side [expr {max($side,[image width $image]+6,[image height $image]+6, [winfo reqwidth $button],\
                                        [winfo reqheight $button])}]
        }
        set length [expr {$side*[llength $controls]}]
        if {$vertical && ($TabButtonOrient eq {vertical})} {
            return [list $side $length $side]
        }
        return [list $length $side $side]
    }
    method PlaceTabAdd {} {
        # Places the tab-add button after the final tab or on the empty hull.
        set TabAddIdle {}
        if {($Book ne {}) && [my UsesTabViewport]} {
            my PlaceScrollTabs
            return
        }
        set button $W.tabAdd
        if {!$TabAddButton || (($Book eq {}) && ([dict get $Roots $W] ne {}))} {
            if {[winfo exists $button]} {
                destroy $button
            }
            return
        }
        set button [my TabAddWidget]
        if {$Book eq {}} {
            set side [lindex [my TabControlSize [list $button]] 2]
            set anchor [dict get {top nw bottom sw left nw right ne} $TabPosition]
            place $button -in $W -anchor $anchor -relx [expr {$TabPosition eq {right}}]\
                    -rely [expr {$TabPosition eq {bottom}}] -x 0 -y 0 -width $side -height $side
            raise $button
        } else {
            my PlaceTabControls [list $button]
        }
    }
    method PlaceTabControls {controls {limit {}}} {
        # Align the controls to the last tab, clamping them to the visible strip when scrolling.
        #  controls - Buttons in display order.
        #  limit - Last allowed start coordinate in notebook pixels, or empty for a fitted strip.
        if {![llength $controls]} {
            return
        }
        set bounds [my TabBounds [lindex [$Book tabs] end]]
        if {$bounds eq {}} {
            foreach button $controls {
                place forget $button
            }
            return
        }
        lassign $bounds x y width height
        set vertical [expr {$TabPosition in {left right}}]
        if {!$vertical && ($height != $TabRowHeight)} {
            # Native tab height is only known after layout. Recompute the reserved space once.
            set TabRowHeight $height
            my SyncTabClose
            return
        }
        lassign [my TabControlSize $controls] groupWidth groupHeight side
        if {$vertical} {
            incr y $height
            if {$limit ne {}} {
                set y [expr {min($limit,$y)}]
            }
            incr x [expr {max(0,($width-$groupWidth)/2)}]
        } else {
            incr x $width
            if {$limit ne {}} {
                set x [expr {min($limit,$x)}]
            }
            incr y [expr {-($groupHeight-$height)/2}]
        }
        foreach button $controls {
            place $button -in $Book -anchor nw -relx 0 -rely 0 -x $x -y $y -width $side -height $side
            raise $button
            if {$vertical && ($TabButtonOrient eq {vertical})} {
                incr y $side
            } else {
                incr x $side
            }
        }
    }
    method UsesTabViewport {} {
        # Tk squeezes tab widths only. Vertical strips need a viewport even in compress mode.
        return [expr {($TabOverflow eq {scroll}) || ($TabPosition in {left right})}]
    }
    method SetTabViewport {} {
        # The native notebook keeps all pages and hit testing. In scroll mode its tab row
        # can extend past the viewport; per-page padding keeps the content area stationary.
        set TabOffset 0
        set TabRowHeight 0
        set RevealTab [$Book select]
        set view $W.tabViewport
        if {[my UsesTabViewport]} {
            if {[winfo exists $view]} {
                return
            }
            pack forget $Book
            ttk::frame $view
            pack $view -fill both -expand 1
            lower $view
            bind $view <Configure> [namespace code {my ScheduleTabAdd}]
            $Book configure -width 1 -height 1
            place $Book -in $view -relwidth 1 -relheight 1
        } else {
            if {[winfo manager $Book] eq {place}} {
                place forget $Book
                destroy $view $Book.scrollleft $Book.scrollright
                foreach tab [$Book tabs] {
                    $Book tab $tab -padding 0
                }
                $Book configure -width 0 -height 0
            }
            pack $Book -fill both -expand 1
        }
    }
    method TabControls {{arrows 0} {refresh 0}} {
        # Returns the active controls in visual order.
        #  arrows - Include previous and next buttons for the current orientation.
        #  refresh - Reapply images and scroll directions when rebuilding the tab style.
        set controls {}
        if {$TabAddButton} {
            lappend controls [my TabAddWidget $refresh]
        } elseif {[winfo exists $W.tabAdd]} {
            destroy $W.tabAdd
        }
        if {$arrows} {
            set directions [expr {$TabPosition in {left right} ? {up down} : {left right}}]
            foreach slot {left right} direction $directions {
                set button $Book.scroll$slot
                set create [expr {![winfo exists $button]}]
                if {$create} {
                    ttk::button $button -style SplitlayoutTabAdd.Toolbutton -width 2 -compound text -padding 1
                }
                if {$create || $refresh || [catch {image type [lindex [$button cget -image] 0]}]} {
                    my StyleTabAdd $button tabscroll$direction
                    $button configure -command [namespace code [list my tabscroll $direction]]
                }
                lappend controls $button
            }
        }
        return $controls
    }
    method PlaceScrollTabs {{direction {}}} {
        # Positions the full-size tab strip, current page and trailing controls.
        #  direction - Optional user scroll request, toward the previous or next labels.
        set view $W.tabViewport
        set tabs [$Book tabs]
        if {![llength $tabs] || ![winfo ismapped $view]} {
            return
        }
        set vertical [expr {$TabPosition in {left right}}]
        set axis [expr {$vertical ? "height" : "width"}]
        set available [winfo $axis $view]
        set extra [expr {max(0,[winfo req$axis $Book]-$available)}]
        # In vertical compress mode the style reserves only +. Add arrow space only
        # after overflow is known, so the controls cannot trigger their own overflow.
        set arrows [expr {$TabOverflow eq {scroll} || $extra > 0}]
        set hadArrows [winfo exists $Book.scrollleft]
        set controls [my TabControls $arrows]
        if {!$arrows && $hadArrows} {
            destroy $Book.scrollleft $Book.scrollright
        }
        lassign [my TabControlSize $controls] controlWidth controlHeight
        if {$TabOverflow eq {compress}} {
            if {$arrows} {
                incr extra $controlHeight
                if {$TabAddButton} {
                    incr extra -[lindex [my TabControlSize [list $W.tabAdd]] 1]
                }
            }
            if {$arrows != $hadArrows} {
                # Update the minimum strip width when automatic arrows appear or disappear.
                my SyncTabClose
            }
        }
        set room [expr {max(1,$available-($vertical ? $controlHeight : $controlWidth))}]
        set offset $TabOffset
        if {$direction ne {}} {
            set offset [expr {$offset + ($direction in {left up} ? -$room : $room)}]
        } elseif {$RevealTab eq [lindex $tabs 0]} {
            # Include the theme's leading margin when revealing the first tab.
            set offset 0
            set RevealTab {}
        } elseif {($RevealTab in $tabs) && ([winfo $axis $Book] == $available+$extra)} {
            set bounds [my TabBounds $RevealTab]
            if {$bounds ne {}} {
                set start [lindex $bounds $vertical]
                set length [lindex $bounds [expr {2+$vertical}]]
                set offset [expr {min($start,max($offset,$start+min($length,$room)-$room))}]
                set RevealTab {}
            }
        }
        set offset [expr {max(0,min($offset,$extra))}]
        set moved [expr {$offset != $TabOffset}]
        set TabOffset $offset
        set tail [expr {$extra-$offset}]
        if {$vertical} {
            set padding [list 0 $offset 0 $tail]
            place configure $Book -x 0 -y [expr {-$offset}] -width 0 -height $extra
        } else {
            set padding [list $offset 0 $tail 0]
            place configure $Book -x [expr {-$offset}] -y 0 -width $extra -height 0
        }
        foreach tab $tabs {
            if {[$Book tab $tab -padding] ne $padding} {
                $Book tab $tab -padding $padding
            }
        }
        my PlaceTabControls $controls [expr {$offset+$room}]
        if {$arrows} {
            $Book.scrollleft state [expr {$offset == 0 ? {disabled} : {!disabled}}]
            $Book.scrollright state [expr {$offset == $extra ? {disabled} : {!disabled}}]
        }
        if {$moved && ($direction ne {})} {
            event generate $W <<SplitlayoutTabScrolled>> -data [dict create direction $direction offset $offset]
        }
    }
    method TabAddStyle {base} {
        # Reserve space in the tab strip so the trailing button cannot cover a squeezed tab.
        set margins [ttk::style lookup $base -tabmargins {} 0]
        lassign $margins left top right bottom
        if {$top eq {}} {
            set top $left
        }
        if {$right eq {}} {
            set right $left
        }
        if {$bottom eq {}} {
            set bottom $top
        }
        set vertical [expr {$TabPosition in {left right}}]
        set arrows [expr {$TabOverflow eq {scroll}}]
        set controls [my TabControls $arrows 1]
        lassign [my TabControlSize $controls] width height
        set minimum 0
        if {$vertical} {
            set bottom [expr {[winfo pixels $Book $bottom]+$height}]
            if {!$arrows && [winfo exists $Book.scrollleft]} {
                set width [lindex [my TabControlSize [my TabControls 1 1]] 0]
            }
            set minimum [expr {max($width,[winfo pixels $Book [ttk::style lookup $base -mintabwidth {} 0]])}]
        } else {
            set right [expr {[winfo pixels $Book $right]+$width}]
            # Split surplus height across the strip so even large icons clear the page.
            if {$TabRowHeight && $height > $TabRowHeight} {
                set extra [expr {$height-$TabRowHeight}]
                set top [expr {[winfo pixels $Book $top]+($extra+1)/2}]
                set bottom [expr {[winfo pixels $Book $bottom]+$extra/2}]
            }
        }
        set margins [list $left $top $right $bottom]
        set style SplitlayoutAdd${minimum}x[join $margins _].$base
        if {[ttk::style lookup $style -tabmargins] ne $margins} {
            ttk::style configure $style -tabmargins $margins
        }
        if {$minimum && [ttk::style lookup $style -mintabwidth] ne $minimum} {
            ttk::style configure $style -mintabwidth $minimum
        }
        return $style
    }
    method TabDoublePress {x y rootX rootY} {
        # Starts inline renaming on a tab label or delegates to the ordinary press handler.
        #  x - Pointer coordinate relative to the notebook along the x axis.
        #  y - Pointer coordinate relative to the notebook along the y axis.
        #  rootX - Pointer screen x coordinate.
        #  rootY - Pointer screen y coordinate.
        #
        # Returns: Tcl break when the gesture is handled.
        set tab [my TabAt $rootX $rootY]
        if {$TabRename && ($tab ne {}) && ([$Book identify element $x $y] eq {label}) &&\
                    ([$Book tab $tab -state] eq {normal}) && ([grab current $W] eq {})} {
            my edittab $tab
            return -code break
        }
        tailcall my TabOrderPress $rootX $rootY
    }
    method ActivateTitleEditor {entry} {
        # Installs shared keyboard, focus and outside-click handling.
        #  entry - Positioned tab or pane title editor.
        set EditEntry $entry
        set CheckingTitle 0
        unset -nocomplain RejectedTitle
        set EditOwner [winfo toplevel $entry]
        raise $entry
        update idletasks
        bind $entry <Return> [namespace code {
            my SubmitTitleEdit
            break
        }]
        bind $entry <Escape> [namespace code {
            my FinishTitleEdit 0
            break
        }]
        bind $entry <FocusOut> [namespace code {
            # A queued FocusOut may arrive after the editor has regained focus.
            if {[focus -displayof %W] ne $EditEntry} {
                my FinishTitleEdit 1
            }
        }]
        # A click on a frame need not change keyboard focus.
        bind $EditOwner <ButtonPress-1> +[namespace code {my TitleEditClick %W}]
        focus $entry
        return $entry
    }
    method TitleEditClick {widget} {
        # Commits an edit when a press lands outside the entry.
        #  widget - Widget receiving the click.
        if {$widget ne $EditEntry} {
            my FinishTitleEdit 1
        }
    }
    method FinishTabEdit {commit} {
        # Handles notebook changes without closing an unrelated pane editor.
        #  commit - True to apply the entered title.
        if {$EditTab ne {}} {
            my FinishTitleEdit $commit
        }
    }
    method SubmitTitleEdit {} {
        # Return validates before closing. Both setters dismiss the editor on acceptance.
        if {$CheckingTitle} {
            return
        }
        set entry $EditEntry
        set title [$entry get]
        set CheckingTitle 1
        try {
            my CommitTitleEdit $EditTab $EditFrame [winfo parent $entry] $title
        } finally {
            set CheckingTitle 0
        }
        if {$EditEntry eq $entry} {
            set RejectedTitle $title
            focus $entry
        }
    }
    method FinishTitleEdit {commit} {
        # Closes the inline editor and releases its temporary click binding.
        #  commit - True to apply the entered title.
        if {![info exists EditEntry] || ($EditEntry eq {})} {
            return
        }
        # A validator may temporarily move focus to a dialog.
        if {$commit && $CheckingTitle} {
            return
        }
        set tab $EditTab
        set frame $EditFrame
        set entry $EditEntry
        set EditEntry {}
        set EditTab {}
        set EditFrame {}
        set script [namespace code {my TitleEditClick %W}]
        if {[winfo exists $EditOwner]} {
            set lines [split [bind $EditOwner <ButtonPress-1>] \n]
            bind $EditOwner <ButtonPress-1> [join [lsearch -all -inline -not -exact $lines $script] \n]
        }
        unset EditOwner
        if {![winfo exists $entry]} {
            return
        }
        set parent [winfo parent $entry]
        set title [$entry get]
        if {[info exists RejectedTitle] && ($title eq $RejectedTitle)} {
            set commit 0
        }
        unset -nocomplain RejectedTitle
        if {[focus -displayof $entry] eq $entry} {
            focus $parent
        }
        destroy $entry
        if {!$commit} {
            return
        }
        my CommitTitleEdit $tab $frame $parent $title
    }
    method CommitTitleEdit {tab frame parent title} {
        # Routes the edit to its setter only if the original target still owns the editor.
        #  tab - Edited page, or empty for a pane.
        #  frame - Edited content frame, or empty for a tab.
        #  parent - Notebook or header canvas.
        #  title - Proposed text.
        if {$tab ne {} && [dict exists $Roots $tab]} {
            my SetTabTitle $tab $title
        } elseif {$frame ne {} && [dict exists $Headers $parent]} {
            set id [dict get $Headers $parent]
            if {[my frame $id] eq $frame} {
                my ContentAppearance header [dict create id $id title $title]
            }
        }
    }
    method TabBounds {tab} {
        # Find a point on the tab along the middle of the native tab strip.
        set page [$Book select]
        if {($page eq {}) || ![winfo ismapped $page]} {
            return
        }
        set width [winfo width $Book]
        set height [winfo height $Book]
        switch $TabPosition {
            top {
                set y [expr {[winfo y $page]/2}]
            }
            bottom {
                set y [expr {($height+[winfo y $page]+[winfo height $page])/2}]
            }
            left {
                set x [expr {[winfo x $page]/2}]
            }
            right {
                set x [expr {($width+[winfo x $page]+[winfo width $page])/2}]
            }
        }
        set vertical [expr {$TabPosition in {left right}}]
        set axis [expr {$vertical ? {y} : {x}}]
        set limit [expr {$vertical ? $height : $width}]
        set index [$Book index $tab]
        # Reuse a point, never a rectangle. Even a hit on the same tab can have new edges after resizing.
        if {[info exists TabProbe] && ($TabProbe < $limit)} {
            set $axis $TabProbe
            if {[$Book index @$x,$y] eq $index} {
                return [my TabRectAt $index $x $y]
            }
        }
        # The trailing controls query the last tab on every layout pass. Start at that end
        # so an overflowing strip does not scan the full width of all preceding labels.
        set last [expr {$tab eq [lindex [$Book tabs] end]}]
        for {set i 0} {$i < $limit} {incr i} {
            set $axis [expr {$last ? $limit-1-$i : $i}]
            if {[$Book index @$x,$y] eq $index} {
                return [my TabRectAt $index $x $y]
            }
        }
        return
    }
    method TabRectAt {index px py} {
        # Find the label edges along both axes using its native hit region.
        foreach axis {x y} coordinate [list $px $py] limit [list [winfo width $Book] [winfo height $Book]] {
            foreach side {low high} outside [list -1 $limit] {
                set inside $coordinate
                while {abs($outside-$inside) > 1} {
                    set mid [expr {($outside+$inside)/2}]
                    set point [expr {$axis eq {x} ? "@$mid,$py" : "@$px,$mid"}]
                    if {[$Book index $point] eq $index} {
                        set inside $mid
                    } else {
                        set outside $mid
                    }
                }
                set ${axis}${side} $inside
            }
            if {$axis eq {x}} {
                set px [expr {($xlow+$xhigh)/2}]
            }
        }
        set TabProbe [expr {$TabPosition in {left right} ? ($ylow+$yhigh)/2 : ($xlow+$xhigh)/2}]
        return [list $xlow $ylow [expr {$xhigh-$xlow+1}] [expr {$yhigh-$ylow+1}]]
    }
    method TabCloseAllowed {tab {detachedByPage {}}} {
        # Checks whether deleting a page would violate a content constraint.
        #  tab - Notebook page path.
        #  detachedByPage - Optional dictionary of detached content indexed by page.
        #
        # Returns: Boolean.
        if {$detachedByPage eq {}} {
            set detachedByPage [my DetachedByPage [list $tab]]
        }
        try {
            my CheckTabDeletion $tab [dict get $detachedByPage $tab]
        } trap {SPLITLAYOUT CONSTRAINT} {} {
            return 0
        }
        return 1
    }
    method TabCloseLayout {layout side} {
        # Insert the close element beside the label, preserving the native theme's padding and focus elements.
        set result {}
        set children 0
        foreach item $layout {
            if {$children} {
                lappend result [my TabCloseLayout $item $side]
            } else {
                if {[lindex [split $item .] end] eq {label}} {
                    lappend result SplitlayoutClose -side $side -sticky {}
                }
                lappend result $item
            }
            set children [expr {$item eq {-children}}]
        }
        return $result
    }
    method SyncTabClose {{themeChanged 0}} {
        # Tk sets the active state independently on each hovered tab. Both images have the same dimensions.
        if {($Book eq {}) || ![winfo exists $Book] || $Closing} {
            return
        }
        set TabCloseSpecs {}
        if {$TabCloseButton ne {none}} {
            if {{SplitlayoutClose} ni [ttk::style element names]} {
                ttk::style element create SplitlayoutClose from default image
            }
            if {![dict size $TabCloseImages]} {
                foreach state {normal disabled} {
                    dict set TabCloseImages blank-$state [image create photo]
                }
            }
            foreach state {normal disabled} action {tabclose tabclosedisabled} {
                set symbol [my ButtonImage $action]
                set blank [dict get $TabCloseImages blank-$state]
                set width [image width $symbol]
                set height [image height $symbol]
                if {([$blank cget -width] != $width) || ([$blank cget -height] != $height)} {
                    $blank configure -width $width -height $height
                }
                set spec [list $symbol]
                if {$TabCloseButton eq {hover}} {
                    set spec [linsert $spec 0 $blank active]
                }
                dict set TabCloseSpecs $state $spec
            }
        }
        # Use a derived style so other managers and ordinary notebooks keep their own edge.
        set base [expr {$TabCloseButton eq {none} ? {TNotebook} : {Splitlayout.TNotebook}}]
        set angle [my TabAngle]
        set style Splitlayout${TabPosition}${angle}.$base
        if {$TabCloseButton ne {none}} {
            # Some themes expand the selected tab or change its padding. Keep the close
            # element and its hit area in the same place while retaining selection colors.
            foreach option {-expand -padding} {
                set mapping [list selected [ttk::style lookup TNotebook.Tab $option {} 0]]
                if {[ttk::style map Splitlayout.TNotebook.Tab $option] ne $mapping} {
                    ttk::style map Splitlayout.TNotebook.Tab $option $mapping
                }
            }
            set side [dict get {0 right 90 top 270 bottom} $angle]
            set layout [my TabCloseLayout [ttk::style layout TNotebook.Tab] $side]
            if {[ttk::style layout $style.Tab] ne $layout} {
                ttk::style layout $style.Tab $layout
            }
        }
        if {$angle && [ttk::style lookup $style.Tab -textangle] ne $angle} {
            ttk::style configure $style.Tab -textangle $angle
        }
        set position [dict get {top nw bottom sw left wn right en} $TabPosition]
        if {[ttk::style lookup $style -tabposition] ne $position} {
            ttk::style configure $style -tabposition $position
        }
        if {$TabAddButton || ($TabOverflow eq {scroll}) || [winfo exists $Book.scrollleft]} {
            set style [my TabAddStyle $style]
        }
        if {$themeChanged || ([$Book cget -style] ne $style)} {
            $Book configure -style $style
        }
        my UpdateTabClose [$Book tabs]
        my ScheduleTabAdd
    }
    method UpdateTabClose {pages} {
        # Apply the current theme's images to pages whose deletion eligibility changed.
        if {![llength $pages] || ![winfo exists $Book]} {
            return
        }
        if {[dict size $TabCloseSpecs]} {
            set detachedByPage [my DetachedByPage $pages]
        }
        foreach tab $pages {
            if {![dict exists $Roots $tab]} {
                continue
            }
            set spec {}
            if {[dict size $TabCloseSpecs]} {
                set state [expr {[my TabCloseAllowed $tab $detachedByPage] ? {normal} : {disabled}}]
                set spec [dict get $TabCloseSpecs $state]
            }
            if {[$Book tab $tab -image] ne $spec} {
                if {[my UsesTabViewport]} {my ScheduleTabAdd}
                $Book tab $tab -image $spec -compound text
            }
            dict unset DirtyTabClose $tab
        }
    }
    method OnTabClose {x y} {
        # Hit-tests the close element at the pointer position.
        #  x - Pointer screen x coordinate.
        #  y - Pointer screen y coordinate.
        #
        # Returns: Boolean.
        if {$TabCloseButton eq {none}} {
            return 0
        }
        set px [expr {$x-[winfo rootx $Book]}]
        set py [expr {$y-[winfo rooty $Book]}]
        return [expr {[$Book identify element $px $py] eq {SplitlayoutClose}}]
    }
    method CheckTab {tab} {
        # Validates that the manager owns the specified notebook page.
        #  tab - Notebook page path.
        #
        # Returns: Page pathname, or an error for an unknown page.
        if {($Book eq {}) || ![dict exists $Roots $tab]} {
            return -code error "unknown tab '$tab'"
        }
        return $tab
    }
    method ActivePage {} {
        # Returns the geometry container for default tree operations.
        if {$Book eq {}} {
            return $W
        }
        return [$Book select]
    }
    method PageOfRoot {root} {
        # Resolves a current logical root to its page, including the plain hull.
        return [lindex [dict keys $Roots] [lsearch -exact [dict values $Roots] $root]]
    }
    method NodePage {id} {
        # Returns the page owning a docked node.
        while {[set parent [dict get $Nodes $id parent]] ne {}} {
            set id $parent
        }
        return [my PageOfRoot $id]
    }
    method CheckPaneStates {states} {
        # Validates a state filter before searching for panes.
        #  states - List of pane states, possibly empty.
        # Returns: Nothing. An unknown state raises an error.
        foreach state $states {
            if {$state ni {docked floating hidden}} {
                return -code error "unknown pane state '$state': expected docked, floating or hidden"
            }
        }
    }
    method PanePage {id} {
        # Resolves a node or detached pane to its current or remembered page.
        #  id - Docked node ID, floating token, or hidden frame pathname.
        # Returns: Owning page, including the hull for a plain layout.
        if {[dict exists $Floating $id]} {
            return [dict get $Floating $id placement page]
        }
        if {[dict exists $Hidden $id]} {
            return [dict get $Hidden $id page]
        }
        return [my NodePage [my Check $id]]
    }
    method CheckEmptyTab {page} {
        # Require the plain layout or an owned page with no current tree.
        if {![dict exists $AllowEmptyPages $page] || ([dict get $Roots $page] ne {})} {
            return -code error "expected a layout or notebook page with zero leaves, got '$page'"
        }
    }
    method VacateRoot {id {remember 0}} {
        # Retain a placeholder only on pages that require a root.
        set root {}
        if {![dict exists $AllowEmptyPages [my PageOfRoot $id]]} {
            set root [my NewLeaf {}]
            if {$remember} {
                dict set Vacancies $root 1
            }
        }
        my ReplaceRoot $id $root
        return $root
    }
    method ReplaceRoot {old new} {
        # Updates one page's root after removal, wrapping, or promotion.
        dict set Roots [my PageOfRoot $old] $new
        dict unset Vacancies $old
    }
    method Check {id {kind {}}} {
        # Validates a logical node identifier and optional node type.
        #  id - Logical node identifier.
        #  kind - Required type, leaf or split; empty disables the type check.
        #
        # Raises an error for an unknown identifier or a mismatched type.
        #
        # Returns: The validated node identifier.
        if {![dict exists $Nodes $id]} {
            return -code error "unknown layout node '$id'"
        }
        if {($kind ne {}) && ([dict get $Nodes $id type] ne $kind)} {
            return -code error "node '$id' is not a $kind"
        }
        return $id
    }
    method Fraction {value} {
        # Validates a two-pane split fraction.
        #  value - Numeric fraction strictly between zero and one.
        #
        # Non-numeric, non-finite, and out-of-range values raise an error.
        #
        # Returns: The fraction converted to a double.
        if {![string is double -strict $value] || [catch {expr {$value > 0.0 && $value < 1.0}} valid] || !$valid} {
            return -code error {ratio must be a finite number strictly between 0 and 1}
        }
        return [expr {double($value)}]
    }
    method Normalize {weights count} {
        # Normalizes a list of positive pane weights.
        #  weights - List of finite positive numeric weights.
        #  count - Required number of weights.
        #
        # Scales before summation to avoid overflow. An incorrect count, invalid weight, or range that underflows a
        # normalized weight to zero raises an error.
        #
        # Returns: Positive normalized weights whose sum is approximately one.
        if {[llength $weights]!=$count} {
            return -code error "expected $count positive weights"
        }
        set largest 0.0
        foreach value $weights {
            if {![string is double -strict $value] || [catch {expr {$value > 0.0 && $value < Inf}} valid] || !$valid} {
                return -code error {weights must be finite positive numbers}
            }
            set largest [expr {max($largest,double($value))}]
        }
        # Scale before summation to avoid overflow for large valid weights.
        set scaled [lmap value $weights {expr {double($value)/$largest}}]
        set sum 0.0
        foreach value $scaled {
            set sum [expr {$sum+$value}]
        }
        set result [lmap value $scaled {expr {$value/$sum}}]
        if {0.0 in $result} {
            return -code error  {weight range is too large to normalize}
        }
        return $result
    }
    method WidgetTree {path} {
        # Builds a recursive Tk widget dictionary.
        #  path - Existing widget pathname to inspect.
        #
        # For managed layout nodes, container is resolved through the logical tree. For other widgets managed by pack,
        # grid, or place, it is their -in target. For other geometry managers it is empty. Children are nested
        # dictionaries in the order returned by winfo children.
        #
        # Returns: A dictionary containing path, parent, class, manager, container, and children.
        set manager [winfo manager $path]
        set container {}
        set id [my node $path]
        if {$id ne {}} {
            set container [my container $path]
        } elseif {$manager in {pack grid place}} {
            set container [dict get [$manager info $path] -in]
        }
        set result [dict create path $path parent [winfo parent $path] class [winfo class $path] manager $manager\
                            container $container]
        dict set result children [lmap child [winfo children $path] {my WidgetTree $child}]
        return $result
    }
    method HullDestroyed {path} {
        # Destroys the object when its hull window is destroyed.
        #  path - Widget pathname reported by the Destroy event.
        #
        # Events for other widgets and recursive teardown are ignored.
        #
        # Returns: Nothing.
        if {($path eq $W) && !$Closing} {
            my destroy
        }
    }

    ### Tree and geometry methods
    method NewContentFrame {suffix} {
        # Allocates the permanent hull child shared by docked, hidden and floating representations.
        #  suffix - Unique serial for this frame.
        # Returns: Content frame path.
        set frame [::labelframe $W.content$suffix -class Frame -relief flat -borderwidth 0 -highlightthickness 0\
                           -background [dict get [my AppearanceDefaults leafopts] -background]]
        bind $frame <<ContextMenu>> [namespace code [list my EmptyPaneClick $frame %W context %b %X %Y]]
        bind $frame <ButtonPress-1> [namespace code [list my EmptyPaneClick $frame %W press 1 %X %Y]]
        bind $frame <B1-Motion> [namespace code [list my EmptyPaneClick $frame %W motion 1 %X %Y]]
        bind $frame <Escape> [namespace code {set PanePress {}}]
        bind $frame <ButtonRelease-1> [namespace code [list my EmptyPaneClick $frame %W release 1 %X %Y]]
        bind $frame <Map> [namespace code [list my ContentMapped $frame]]
        bind $frame <Destroy> [namespace code [list my ContentTitleDestroyed $frame %W]]
        return $frame
    }
    method NewLeaf {parent {frame {}}} {
        # Allocates a leaf record and optionally creates its content frame.
        #  parent - Logical parent identifier, or empty for a root.
        #  frame - Existing content frame to reuse; empty creates a borderless labelframe with class Frame that supports
        #  wm manage.
        #
        # A newly created frame is an immediate Tk child of the hull. This helper does not attach the leaf to its parent
        # or rebuild the layout.
        #
        # Returns: The new leaf identifier.
        set id n[incr Serial]
        if {$frame eq {}} {
            set frame [my NewContentFrame $Serial]
        }
        dict set Nodes $id [dict create type leaf parent $parent widget $frame]
        return $id
    }
    method NewSplitWidget {id orient} {
        # Creates a panedwindow with the layout sash and lifecycle bindings.
        #  id - Logical split identifier used by geometry callbacks.
        #  orient - Panedwindow orientation: horizontal or vertical.
        #
        # Does not modify node records or attach panes. Used by split and move.
        #
        # Returns: The new panedwindow pathname.
        set pw [ttk::panedwindow $W.split[incr Serial] -orient $orient]
        # A dedicated tag AFTER the class tag captures the position after Tk's
        # sash bindings have moved it. It cannot affect application bindings.
        set motionTag ${Tag}Sash
        bind $motionTag <B1-Motion> [namespace code {my SashMoved %W}]
        bind $motionTag <ButtonRelease-1> [namespace code {my FinishNativeSash %W}]
        set tags [bindtags $pw]
        bindtags $pw [linsert $tags 2 $motionTag]
        set deferredTag ${Tag}Deferred
        bind $deferredTag <ButtonPress-1> [namespace code {my DeferredPress %W %X %Y %x %y}]
        bind $deferredTag <B1-Motion> [namespace code {my DeferredMotion %W %X %Y}]
        bind $deferredTag <ButtonRelease-1> [namespace code {my DeferredRelease %W %X %Y}]
        bind $deferredTag <Escape> [namespace code {my DeferredEscape}]
        bind $deferredTag <Unmap> [namespace code {
            if {![my TabDragging]} {
                my CancelDrag
            }
        }]
        bindtags $pw [linsert [bindtags $pw] 0 $deferredTag]
        bind $pw <Configure> [namespace code [list my SplitConfigure $id]]
        bind $pw <<ThemeChanged>> [namespace code {my RefreshMinimums}]
        return $pw
    }
    method Detach {path {parent {}}} {
        # Removes a managed widget from its current geometry manager.
        #  path - Widget pathname to detach.
        #  parent - Known logical parent, when available before a tree edit.
        #
        # Handles pack, grid, place, and the layout panedwindows. The widget and its descendants are neither destroyed
        # nor reparented.
        #
        # Returns: Nothing.
        set manager [winfo manager $path]
        switch -- $manager {
            {} {
                return
            }
            pack {
                pack forget $path
            }
            grid {
                grid forget $path
            }
            place {
                place forget $path
            }
            default {
                if {$parent ne {}} {
                    set pw [my panedwindow $parent]
                    if {$path in [$pw panes]} {
                        $pw forget $path
                        return
                    }
                }
                # Native classic and themed panedwindows may use different
                # manager names across Tk versions. Query known split widgets.
                dict for {id data} $Nodes {
                    if {[dict get $data type] eq {split}} {
                        set pw [dict get $data widget]
                        if {[winfo exists $pw] && ($path in [$pw panes])} {
                            $pw forget $path
                            return
                        }
                    }
                }
            }
        }
    }
    method InsertSibling {source target before {division {0.5 0.5}} {restoreParent 0}} {
        # Insert source beside target in an existing split. Normally they divide the target's share.
        # When restoring to the original parent, division is relative to the whole split instead.
        set parent [my parent $target]
        lassign $division share other
        lassign [my LinkSibling Nodes $parent $source $target $before] targetIndex at
        set weights [dict get $Nodes $parent proportions]
        if {$restoreParent} {
            set weights [lmap weight $weights {expr {$weight*$other}}]
        } else {
            set weight [lindex $weights $targetIndex]
            lset weights $targetIndex [expr {$weight*$other}]
            set share [expr {$weight*$share}]
        }
        dict set Nodes $parent proportions [linsert $weights $at $share]
    }
    method NewWrapper {target orient} {
        # Allocate the panedwindow before the caller detaches the source. A leaf becomes the split
        # in place, while an existing split keeps its ID and gains a new parent.
        set wrapper $target
        if {[my type $target] eq {split}} {
            set wrapper n[incr Serial]
        }
        return [list $wrapper [my NewSplitWidget $wrapper $orient]]
    }
    method WrapTarget {source target wrapper pw orient before division} {
        # Install the prepared split at the target's position. The division is in source/target order.
        set parent [my parent $target]
        if {$wrapper eq $target} {
            set retained [my NewLeaf $wrapper [my frame $target]]
            my RemovePanel $target
        } else {
            set retained $target
        }
        set weights [expr {$before ? $division : [lreverse $division]}]
        set split [dict create type split parent $parent widget $pw orient $orient proportions $weights]
        my LinkWrapper Nodes $source $target $wrapper $retained $before $split
        if {($wrapper ne $target) && ($parent eq {})} {
            my ReplaceRoot $target $wrapper
        }
    }
    method UnlinkChild {modelVar parent child} {
        # Remove only the parent's link. Return the old index for the live pane weights.
        upvar 1 $modelVar model
        set children [dict get $model $parent children]
        set at [lsearch -exact $children $child]
        dict set model $parent children [lreplace $children $at $at]
        return $at
    }
    method LinkSibling {modelVar parent source target before} {
        # Insert beside the target and return its original index and the source's insertion index.
        upvar 1 $modelVar model
        set children [dict get $model $parent children]
        set targetIndex [lsearch -exact $children $target]
        set at [expr {$before ? $targetIndex : $targetIndex+1}]
        dict set model $parent children [linsert $children $at $source]
        dict set model $source parent $parent
        return [list $targetIndex $at]
    }
    method LinkWrapper {modelVar source target wrapper retained before split} {
        # A converted leaf keeps the target ID. An existing split becomes a child of a new wrapper.
        upvar 1 $modelVar model
        set parent [dict get $split parent]
        if {($wrapper ne $target) && ($parent ne {})} {
            my ReplaceChild model $parent $target $wrapper
        }
        dict set model $source parent $wrapper
        dict set model $retained parent $wrapper
        dict set split children [expr {$before ? [list $source $retained] : [list $retained $source]}]
        dict set model $wrapper $split
    }
    method LinkSurvivor {modelVar grand parent survivor} {
        # Promote the survivor into its parent's former slot.
        upvar 1 $modelVar model
        dict set model $survivor parent $grand
        if {$grand ne {}} {
            my ReplaceChild model $grand $parent $survivor
        }
    }
    method ReplaceChild {modelVar parent old new} {
        # Replace a child in the same pane slot in the live or proposed tree.
        upvar 1 $modelVar model
        set children [dict get $model $parent children]
        lset children [lsearch -exact $children $old] $new
        dict set model $parent children $children
    }
    method Placement {model target side} {
        # Determines how a live or proposed tree accepts a pane beside target.
        #  model - Node dictionary before insertion.
        #  target - Leaf or split. A before/after target must have a parent.
        #  side - left, right, top, bottom, before, or after.
        # Returns: Parent, split orientation, whether the source comes first, and whether to wrap the target.
        set parent [dict get $model $target parent]
        set before [expr {$side in {left top before}}]
        if {$side in {before after}} {
            set orient [dict get $model $parent orient]
            set wrap 0
        } else {
            set orient [expr {$side in {left right} ? {horizontal} : {vertical}}]
            set wrap [expr {($parent eq {}) || ([dict get $model $parent orient] ne $orient)}]
        }
        return [list $parent $orient $before $wrap]
    }
    method PageNodes {pages} {
        # Return node records for the requested pages, or the whole layout.
        if {$pages eq {*}} {
            return $Nodes
        }
        set nodes {}
        set pending {}
        foreach page $pages {
            set root [dict get $Roots $page]
            if {$root ne {}} {
                lappend pending $root
            }
        }
        for {set i 0} {$i < [llength $pending]} {incr i} {
            set id [lindex $pending $i]
            set data [dict get $Nodes $id]
            dict set nodes $id $data
            if {[dict exists $data children]} {
                lappend pending {*}[dict get $data children]
            }
        }
        return $nodes
    }
    method DetachPages {nodes} {
        # Inspect actual pane membership: after a cross-tab move, logical parents already describe the new tree.
        set paths {}
        set splits {}
        dict for {id data} $nodes {
            set path [dict get $data widget]
            dict set paths $path 1
            if {[dict get $data type] eq {split}} {
                lappend splits $path
            }
            if {[dict exists $Borders $id]} {
                dict set paths [dict get $Borders $id] 1
            }
            if {[dict exists $Panels $id]} {
                dict set paths [dict get $Panels $id pane] 1
            }
        }
        foreach pw $splits {
            foreach path [$pw panes] {
                if {[dict exists $paths $path]} {
                    $pw forget $path
                    dict unset paths $path
                }
            }
        }
        foreach path [dict keys $paths] {
            my Detach $path
        }
    }
    method Rebuild {{pages *}} {
        # Detach all affected pages before attaching any, so content can move between geometry containers.
        #  pages - Page paths affected by a tree edit, or * for a manager-wide change.
        my CancelDrag
        set nodes [my PageNodes $pages]
        my DetachPages $nodes
        if {$pages eq {*}} {
            foreach token [dict keys $Floating] {
                my SyncFloatingGrip $token
            }
        }
        dict for {id data} $nodes {
            if {[dict get $data type] eq {leaf}} {
                my SyncLeafPanel $id
            }
        }
        my SyncBorders $nodes
        if {$pages eq {*}} {
            set pages [dict keys $Roots]
        }
        foreach page $pages {
            set root [dict get $Roots $page]
            if {$root eq {}} {
                continue
            }
            my Attach $root
            pack [my widget $root] -in [my PageBody $page] -fill both -expand 1
            my Stack $root
        }
        if {$Book ne {}} {
            foreach page $pages {
                dict set DirtyTabClose $page 1
            }
        }
        my ScheduleTabAdd
        my RefreshHeaders
    }
    method AttachNewLeaf {page root} {
        # New roots have no geometry to detach and no siblings to restack.
        my SyncLeafPanel $root
        my Attach $root
        pack [my widget $root] -in [my PageBody $page] -fill both -expand 1
        my Stack $root
        my RefreshHeaders
    }
    method Attach {id} {
        # Recursively attaches a subtree to its panedwindows.
        #  id - Existing subtree root identifier.
        #
        # A leaf content frame is packed into its optional pane wrapper. Split children are added in logical order with
        # integer weights derived from stored proportions. Sash placement is scheduled at idle.
        #
        # Returns: Nothing.
        if {[my type $id] eq {leaf}} {
            if {[dict exists $Panels $id]} {
                pack [my frame $id] -in [my widget $id] -side top -fill both -expand 1
            }
            return
        }
        set pw [my panedwindow $id]
        if {[dict exists $Borders $id]} {
            pack $pw -in [my widget $id] -fill both -expand 1 -padx [dict get $Settings structureopts -padding]\
                    -pady [dict get $Settings structureopts -padding]
        }
        foreach child [my children $id] fraction [dict get $Nodes $id proportions] {
            my Attach $child
            $pw add [my widget $child] -weight [expr {max(1,round(10000*$fraction))}]
        }
        my Schedule $id
    }
    method Stack {id} {
        # Raises managed widgets in logical ancestor-before-child order.
        #  id - Existing subtree root identifier.
        #
        # The widgets are actual Tk siblings. Raising logical children after their containers keeps content visible
        # above the panedwindows that manage it.
        #
        # Returns: Nothing.

        # Sibling windows must be above their geometry containers, including
        # content created before a later split. All are children of W.
        raise [my widget $id]
        if {[dict exists $Borders $id]} {
            raise [my panedwindow $id]
        }
        if {[dict exists $Panels $id]} {
            raise [my frame $id]
        }
        foreach child [my children $id] {
            my Stack $child
        }
    }
    method Schedule {id} {
        # Schedules one idle geometry application for a split.
        #  id - Split identifier to schedule.
        #
        # Does nothing during teardown, for a removed node, or when that node already has an idle application pending.
        #
        # Returns: Nothing.
        if {$Closing || ![dict exists $Nodes $id] || [dict exists $Pending $id]} {
            return
        }
        dict set Pending $id [after idle [namespace code [list my ApplyRatio $id]]]
    }
    method ApplyRatio {id} {
        # Applies stored split proportions to pane weights and sash positions.
        #  id - Split identifier whose idle callback is running.
        #
        # Clears the pending token and ignores removed nodes or unusable geometry. Cumulative proportions determine
        # sash positions along the split extent, adjusted for configured recursive minima. Two passes avoid nested event
        # processing.
        #
        # Returns: Nothing.
        if {[dict exists $Pending $id]} {
            dict unset Pending $id
        }
        if {$Closing || ![dict exists $Nodes $id] || ([my type $id] ne {split})} {
            return
        }
        set pw [my panedwindow $id]
        if {![winfo exists $pw] || ([llength [$pw panes]] < 2)} {
            return
        }
        set size [my Extent $id]
        if {$size <= 1} {
            return
        }
        set positions {}
        set sum 0.0
        foreach child [my children $id] fraction [dict get $Nodes $id proportions] {
            set pane [my widget $child]
            set weight [expr {max(1,round(10000*$fraction))}]
            if {[$pw pane $pane -weight] != $weight} {
                $pw pane $pane -weight $weight
            }
            set sum [expr {$sum+$fraction}]
            lappend positions [expr {round($size*$sum)}]
        }
        if {[dict size $Minimums]} {
            set gap [my SashThickness $id]
            set count [llength [my children $id]]
            set extents [my AllocateMinimums [expr {$size-($count-1)*$gap}] [dict get $Nodes $id proportions]\
                                 [my PaneMinimums $id]]
            set positions {}
            set position 0
            foreach extent $extents {
                incr position $extent
                lappend positions $position
                incr position $gap
            }
        }
        # Moving a sash can constrain its neighbours. Two passes establish
        # all ordered target positions regardless of the previous positions.
        set last [expr {[llength $positions]-2}]
        for {set i $last} {$i>=0} {incr i -1} {
            set target [lindex $positions $i]
            if {[$pw sashpos $i] != $target} {
                $pw sashpos $i $target
            }
        }
        for {set i 0} {$i<=$last} {incr i} {
            set target [lindex $positions $i]
            if {[$pw sashpos $i] != $target} {
                $pw sashpos $i $target
            }
        }
    }
    method Extent {id} {
        # Returns the size of a split along its orientation.
        #  id - Existing split identifier.
        #
        # Returns: The panedwindow width for a horizontal split, or height for a vertical split.
        if {[dict get $Nodes $id orient] eq {horizontal}} {
            return [winfo width [my panedwindow $id]]
        }
        return [winfo height [my panedwindow $id]]
    }
    method Capture {id} {
        # Stores proportions derived from the current sash positions.
        #  id - Existing split identifier.
        #
        # Capture is skipped while geometry application is pending or when the panedwindow is unmapped, too small, or
        # has an unexpected pane count. Captured shares are bounded away from zero and normalized; this helper does not
        # move sashes.
        #
        # Returns: Nothing.
        if {[dict exists $Pending $id]} {
            return
        }
        set pw [my panedwindow $id]
        set count [llength [my children $id]]
        if {[dict size $Minimums]} {
            set gap [my SashThickness $id]
            set available [expr {[my Extent $id]-($count-1)*$gap}]
            set minimum 0
            foreach value [my PaneMinimums $id] {
                incr minimum $value
            }
            if {$available < $minimum} {
                return
            }
            if {[winfo ismapped $pw] && ([llength [$pw panes]] == $count) && ($available > 0)} {
                set weights {}
                set previous 0
                for {set i 0} {$i < $count-1} {incr i} {
                    set position [$pw sashpos $i]
                    lappend weights [expr {max(0.000001,$position-$previous)}]
                    set previous [expr {$position+$gap}]
                }
                lappend weights [expr {max(0.000001,[my Extent $id]-$previous)}]
                dict set Nodes $id proportions [my Normalize $weights $count]
            }
            return
        }
        if {[winfo ismapped $pw] && ([llength [$pw panes]] == $count) && ([my Extent $id] > 1)} {
            set weights {}
            set previous 0.0
            for {set i 0} {$i<$count-1} {incr i} {
                set position [expr {double([$pw sashpos $i])/[my Extent $id]}]
                lappend weights [expr {max(0.000001,$position-$previous)}]
                set previous $position
            }
            lappend weights [expr {max(0.000001,1.0-$previous)}]
            dict set Nodes $id proportions [my Normalize $weights $count]
        }
    }
    method CaptureAll {{pages *}} {
        # Captures usable sash proportions for splits on the requested pages.
        #
        # Each split is subject to the pending-geometry and visibility checks performed by Capture.
        #
        # Returns: Nothing.
        dict for {id data} [my PageNodes $pages] {
            if {[dict get $data type] eq {split}} {
                my Capture $id
            }
        }
    }
    method SetProportions {id values} {
        # Applies normalized weights and reports a change to the requested proportions.
        #  id - Split node.
        #  values - One positive fraction per child in pane order.
        my ValidateResize $id $values
        my CancelDrag
        set old [dict get $Nodes $id proportions]
        dict set Nodes $id proportions $values
        my Schedule $id
        foreach a $old b $values {
            if {$a != $b} {
                my Changed proportions {} {} page [my NodePage $id] node $id proportions $values
                break
            }
        }
    }
    method FinishNativeSash {pw} {
        # Captures the position after the ttk release binding completes.
        #  pw - Panedwindow receiving the release.
        my SashMoved $pw
        if {($LivePress ne {}) && ([dict get $LivePress pw] eq $pw)} {
            set press $LivePress
            set LivePress {}
            if {![dict get $press cancelled]} {
                my ReportSash $pw [dict get $press sash] [dict get $press position]
            }
        }
    }
    method ReportSash {pw sash start} {
        # Publishes the final proportions when a sash moved during the gesture.
        #  pw - Panedwindow that owns the sash.
        #  sash - Zero-based sash index.
        #  start - Sash position in pixels when the press was accepted.
        if {[$pw sashpos $sash] != $start} {
            set id [my node $pw]
            my Changed proportions {} {} page [my NodePage $id] node $id proportions [dict get $Nodes $id proportions]
        }
    }
    method SashMoved {pw} {
        # Records pane proportions after a sash gesture.
        #  pw - Panedwindow pathname reported by the sash binding.
        #
        # Ignores a pathname with no corresponding layout node. Cancels a pending geometry application before capturing
        # the resulting sash positions.
        #
        # Returns: Nothing.
        set id [my node $pw]
        if {$id eq {}} {
            return
        }
        if {[dict exists $Pending $id]} {
            after cancel [dict get $Pending $id]
            dict unset Pending $id
        }
        my Capture $id
    }
    method ForgetNode {id} {
        # Retire the decoration with its node; content frames remain children of the hull.
        my RemovePanel $id
        my RemoveBorder $id
        dict unset Nodes $id
        dict unset NodeRules $id
    }
    method Drop {id} {
        # Destroys a logical subtree and all of its content.
        #  id - Existing subtree root identifier.
        #
        # Cancels deferred dragging and pending callbacks for removed nodes. This internal helper removes records and
        # widgets recursively, but does not repair the parent child list or select a new root.
        #
        # Returns: Destroyed content frame paths in pane order, excluding unused return slots.
        my CancelDrag
        set removed {}
        if {([my type $id] eq {leaf}) && ![my UnusedVacancy $id]} {
            lappend removed [my frame $id]
        }
        foreach child [my children $id] {
            lappend removed {*}[my Drop $child]
        }
        if {[dict exists $Pending $id]} {
            after cancel [dict get $Pending $id]
            dict unset Pending $id
        }
        set path [dict get $Nodes $id widget]
        my ForgetNode $id
        destroy $path
        return $removed
    }
    method CollapseParent {parent} {
        # Return the remaining split, its promoted child, or empty when the removed node was a root.
        if {$parent eq {}} {
            return
        }
        set children [my children $parent]
        if {[llength $children] == 1} {
            set survivor [lindex $children 0]
            my Promote $parent $survivor
            return $survivor
        }
        return $parent
    }
    method Promote {parent survivor} {
        # Replaces a split with its surviving child.
        #  parent - Split identifier to remove.
        #  survivor - Child identifier to promote.
        #
        # The caller must already have removed the other children. Detaches the survivor, destroys the parent
        # panedwindow, and updates the grandparent or root link. The grandparent pane share is retained. The caller
        # rebuilds geometry afterward.
        #
        # Returns: Nothing.
        set grand [my parent $parent]
        my Detach [my widget $survivor] $parent
        if {[dict exists $Pending $parent]} {
            after cancel [dict get $Pending $parent]
            dict unset Pending $parent
        }
        set pw [my panedwindow $parent]
        my ForgetNode $parent
        destroy $pw
        my LinkSurvivor Nodes $grand $parent $survivor
        if {$grand eq {}} {
            my ReplaceRoot $parent $survivor
        }
    }
    method SplitConfigure {id} {
        # Handles a split geometry change.
        #  id - Split identifier reported by the Configure binding.
        #
        # Cancels a deferred gesture because its saved coordinates may be stale, then schedules application of the
        # split and ancestor proportions. Nested requests can change ancestor sashes without resizing their windows.
        #
        # Returns: Nothing.

        if {![my TabDragging]} {
            my CancelDock
        }
        # An external resize/move invalidates preview coordinates. Cancel the
        # preview and let the normal ratio handler process the new geometry.
        if {$Drag ne {} && !$Opaque} {
            my CancelDrag
        }
        my Schedule $id
        # A nested split can change its parent's sash allocation through a geometry request without changing
        # the parent's outer size. Reapply ancestor proportions even when no parent Configure event is emitted.
        if {[dict exists $Nodes $id]} {
            set parent [my parent $id]
            while {$parent ne {}} {
                my Schedule $parent
                set parent [my parent $parent]
            }
        }
    }

    ### Constraint validation methods
    method CheckLockedSides {sides errorFormat} {
        # Checks the side names supplied by a constraint update or snapshot.
        #  sides - List of protected edges.
        #  errorFormat - Diagnostic format with one placeholder for the unknown side.
        foreach side $sides {
            if {$side ni {left right top bottom}} {
                return -code error [format $errorFormat $side]
            }
        }
    }
    method CheckConstraintLimit {option value} {
        # Checks the integer range for a subtree constraint.
        #  option - Constraint name including its leading dash.
        #  value - Proposed or serialized limit.
        set lower [expr {$option eq {-minleaves} ? 0 : -1}]
        if {![string is entier -strict $value] || ($value < $lower) || ($value > 2147483647)} {
            return -code error "$option requires an integer from $lower to 2147483647"
        }
    }
    method ConstraintError {id option message} {
        # Raises a structured policy rejection before any layout mutation.
        #  id - Node or floating identifier causing the rejection.
        #  option - Violated constraint name.
        #  message - Human-readable explanation.
        # Returns: Error with code SPLITLAYOUT CONSTRAINT option id.
        return -code error -errorcode [list SPLITLAYOUT CONSTRAINT $option $id] "$option on '$id': $message"
    }
    method CheckDestroy {id kind frame} {
        # Splits carry their own protection. Leaf, hidden and floating protection follows the frame.
        if {$kind eq {split}} {
            if {[dict exists $NodeRules $id -nodestroy] && [dict get $NodeRules $id -nodestroy]} {
                my ConstraintError $id -nodestroy {operation would delete or collapse this split}
            }
        } elseif {[dict exists $ContentRules $frame -nodestroy] && [dict get $ContentRules $frame -nodestroy]} {
            switch $kind {
                leaf {
                    my ConstraintError $id -nodestroy {operation would destroy protected content}
                }
                floating {
                    my ConstraintError $id -nodestroy {operation would destroy protected floating content}
                }
                hidden {
                    my ConstraintError $id -nodestroy {deletion of hidden content is disabled}
                }
            }
        }
    }
    method ModelStats {model id} {
        # Calculates logical subtree size without consulting Tk geometry.
        #  model - Node dictionary, real or proposed.
        #  id - Subtree root.
        # Returns: Leaf count and edge depth; a leaf is {1 0}.
        if {[dict get $model $id type] eq {leaf}} {
            return {1 0}
        }
        set count 0
        set depth 0
        foreach child [dict get $model $id children] {
            lassign [my ModelStats $model $child] n d
            incr count $n
            set depth [expr {max($depth,$d+1)}]
        }
        return [list $count $depth]
    }
    method ValidateLimits {model rules replacements} {
        # Checks subtree bounds on the complete result, including collapsed-parent replacements.
        #  model - Proposed node dictionary.
        #  rules - Explicit node constraints.
        #  replacements - Collapsed node to surviving subtree mapping.
        #
        # Explicitly deleted subtrees no longer have limits; collapse cannot evade the old parent's lower bound.
        # Returns: Nothing, or a structured constraint error.
        classvariable ConstraintDefaults
        dict for {id settings} $rules {
            set target $id
            while {[dict exists $replacements $target]} {
                set target [dict get $replacements $target]
            }
            if {![dict exists $model $target]} {
                continue
            }
            set settings [dict merge $ConstraintDefaults $settings]
            set low [dict get $settings -minleaves]
            set high [dict get $settings -maxleaves]
            set maximum [dict get $settings -maxdepth]
            if {$high >= 0 && $low > $high} {
                my ConstraintError $id -minleaves {minimum leaf count exceeds maximum}
            }
            lassign [my ModelStats $model $target] count depth
            if {$count < $low} {
                my ConstraintError $id -minleaves "operation leaves $count leaves; requires $low"
            }
            if {($high >= 0) && ($count > $high)} {
                my ConstraintError $id -maxleaves "operation leaves $count leaves; maximum is $high"
            }
            if {($maximum >= 0) && ($depth > $maximum)} {
                my ConstraintError $id -maxdepth "operation creates depth $depth; maximum is $maximum"
            }
        }
    }
    method ModelLeaf {modelVar parent {frame {}}} {
        # Adds a synthetic leaf to a caller-owned proposed model.
        #  modelVar - Caller variable holding the node dictionary.
        #  parent - Proposed parent identifier.
        #  frame - Retained content pathname; omitted means new content.
        # Returns: A synthetic identifier that cannot collide with real n-prefixed IDs.
        upvar 1 $modelVar model
        set i 0
        while {[dict exists $model @new[incr i]]} {}
        set id @new$i
        if {$frame eq {}} {
            set frame @content$i
        }
        dict set model $id [dict create type leaf parent $parent widget $frame]
        return $id
    }
    method ModelDrop {modelVar id} {
        # Removes a subtree from a proposed model without destroying widgets.
        #  modelVar - Caller node dictionary variable.
        #  id - Subtree to remove.
        # Returns: Nothing.
        upvar 1 $modelVar model
        if {[dict get $model $id type] eq {split}} {
            foreach child [dict get $model $id children] {
                my ModelDrop model $child
            }
        }
        dict unset model $id
    }
    method ModelCollapse {modelVar replacementVar parent} {
        # Promotes a singleton child in a proposed tree and records the vanished parent for validation.
        #  modelVar - Caller node dictionary variable.
        #  replacementVar - Caller collapsed-parent dictionary variable.
        #  parent - Split to collapse if it has one child.
        # Returns: Nothing.
        upvar 1 $modelVar model $replacementVar replacements
        if {($parent eq {}) || ![dict exists $model $parent]} {
            return
        }
        set children [dict get $model $parent children]
        if {[llength $children] != 1} {
            return
        }
        set survivor [lindex $children 0]
        set grand [dict get $model $parent parent]
        my LinkSurvivor model $grand $parent $survivor
        dict unset model $parent
        dict set replacements $parent $survivor
    }
    method ModelAttach {modelVar source target side} {
        # Inserts a proposed leaf using the same edge and sibling semantics as move/dock.
        #  modelVar - Caller node dictionary variable.
        #  source - Detached leaf identifier.
        #  target - Existing target node.
        #  side - left, right, top, bottom, before, or after.
        # Returns: Nothing.
        upvar 1 $modelVar model
        lassign [my Placement $model $target $side] parent orient before wrap
        if {$wrap} {
            if {[dict get $model $target type] eq {leaf}} {
                set wrapper $target
                set retained [my ModelLeaf model $wrapper [dict get $model $target widget]]
            } else {
                set wrapper [my ModelLeaf model $parent]
                set retained $target
            }
            set split [dict create type split parent $parent widget @split orient $orient]
            my LinkWrapper model $source $target $wrapper $retained $before $split
        } else {
            my LinkSibling model $parent $source $target $before
        }
    }
    method IsRootBoundary {model id orient end} {
        # Tests whether a subtree edge coincides with the outer root boundary in the proposed layout.
        #  model - Proposed nodes after detaching a moving source.
        #  id - Subtree whose edge is being considered.
        #  orient - Axis perpendicular to the edge: horizontal or vertical.
        #  end - first for left/top, last for right/bottom.
        #
        # Parallel ancestors must expose this child at the selected end. Perpendicular ancestors expose every
        # child on that edge. This uses topology rather than mapped pixel coordinates.
        # Returns: Boolean. Internal ancestor sashes are never root boundaries.
        while {[set parent [dict get $model $id parent]] ne {}} {
            if {[dict get $model $parent orient] eq $orient} {
                set children [dict get $model $parent children]
                set index [expr {$end eq {first} ? 0 : [llength $children]-1}]
                if {[lindex $children $index] ne $id} {
                    return 0
                }
            }
            set id $parent
        }
        return 1
    }
    method BoundaryLocked {model id orient end {descend 0}} {
        # Finds a blocked leaf edge, optionally propagating descendant locks at a root outer boundary.
        #  model - Proposed node dictionary, with the moving source detached.
        #  id - Direct neighbor or subtree at the insertion boundary.
        #  orient - Axis perpendicular to the boundary: horizontal or vertical.
        #  end - first for left/top, last for right/bottom.
        #  descend - Whether this boundary coincides with an outer root edge; default false.
        #
        # Internal split neighbors do not inherit descendant locks. At root edges, parallel splits expose only
        # their end child and perpendicular splits expose all children. Only the selected physical side is checked.
        # Returns: The blocking leaf identifier, or empty.
        classvariable ConstraintDefaults
        if {[dict get $model $id type] ne {leaf}} {
            if {!$descend} {
                return
            }
            set children [dict get $model $id children]
            if {[dict get $model $id orient] eq $orient} {
                set index [expr {$end eq {first} ? 0 : [llength $children]-1}]
                set children [lrange $children $index $index]
            }
            foreach child $children {
                set locked [my BoundaryLocked $model $child $orient $end 1]
                if {$locked ne {}} {
                    return $locked
                }
            }
            return
        }
        set frame [dict get $model $id widget]
        if {![dict exists $ContentRules $frame -locked] || ![dict get $ContentRules $frame -locked]} {
            return
        }
        set settings [dict merge $ConstraintDefaults [dict get $ContentRules $frame]]
        if {$orient eq {horizontal}} {
            set side [expr {$end eq {first} ? {left} : {right}}]
        } else {
            set side [expr {$end eq {first} ? {top} : {bottom}}]
        }
        if {$side in [dict get $settings -lockedside]} {
            return $id
        }
        return
    }
    method ValidatePlacement {model target side} {
        # Rejects move/dock destinations whose insertion boundary touches locked content.
        #  model - Proposed tree before insertion, with any moving source detached.
        #  target - Target leaf or split.
        #  side - left, right, top, bottom, before, or after.
        #
        # A shared insertion slot checks its two direct neighbors, regardless of which one is named.
        # Descendant locks propagate only where this boundary coincides with an outer root edge.
        # Returns: Nothing, or a structured -locked constraint error identifying the blocking leaf.
        lassign [my Placement $model $target $side] parent orient before wrap
        if {$wrap} {
            set boundaries [list $target [expr {$before ? {first} : {last}}]]
        } else {
            set children [dict get $model $parent children]
            set at [lsearch -exact $children $target]
            if {!$before} {
                incr at
            }
            set boundaries {}
            if {$at > 0} {
                lappend boundaries [lindex $children [expr {$at-1}]] last
            }
            if {$at < [llength $children]} {
                lappend boundaries [lindex $children $at] first
            }
        }
        foreach {id end} $boundaries {
            set locked [my BoundaryLocked $model $id $orient $end [my IsRootBoundary $model $id $orient $end]]
            if {$locked ne {}} {
                my ConstraintError $locked -locked {placement beside locked content is disabled}
            }
        }
    }
    method ValidateOperation {operation args} {
        # Preflights a canonical operation using an isolated logical model.
        #  operation - split, add, insert, move, swap, remove, retain, clear, hide, undock, or dock.
        #  args - Validated operation operands; dock uses token, side, target, and placeholder-replacement boolean.
        #
        # No widgets, IDs, bindings, proportions, callbacks, or gesture state are mutated. Surviving content paths
        # distinguish deletion from leaf-to-split conversion and undocking. The final model validates all ancestors.
        # Returns: Nothing, or a structured constraint error.
        # A root removal or transfer would discard all docked content on its page, even when
        # VacateRoot would supply a new placeholder. Detached identifiers have no node record.
        if {$ProtectLastPane && $operation in {remove hide undock move clear}} {
            set source [expr {$operation eq {clear} ? [my root] : [lindex $args 0]}]
            if {[dict exists $Nodes $source] && [dict get $Nodes $source parent] eq {}} {
                if {$operation ne {move} || $source ne [lindex $args 2]} {
                    my ConstraintError $source -protectlastpane {cannot remove the last docked pane from its page}
                }
            }
        }
        if {![dict size $NodeRules] && ![dict size $ContentRules]} {
            return
        }
        set model $Nodes
        set replacements {}
        set floats $Floating
        foreach frame [dict keys $Hidden] {dict set floats $frame [dict create frame $frame]}
        set id [lindex $args 0]
        switch $operation {
            split {
                lassign $args id orient keep
                set frame [dict get $model $id widget]
                set a [my ModelLeaf model $id]
                set b [my ModelLeaf model $id]
                dict set model [expr {$keep eq {first} ? $a : $b}] widget $frame
                dict set model $id [dict create type split parent [my parent $id] widget @split orient $orient\
                                            children [list $a $b]]
            }
            add - insert {
                lassign $args id side
                if {$operation eq {add}} {
                    my ValidatePlacement $model $id $side
                }
                set source [my ModelLeaf model {}]
                my ModelAttach model $source $id $side
            }
            move {
                lassign $args source side target
                if {$source eq $target} {
                    return
                }
                if {[my constraints $source -nomove]} {
                    my ConstraintError $source -nomove {direct movement is disabled}
                }
                set parent [dict get $model $source parent]
                if {$parent ne {}} {
                    my UnlinkChild model $parent $source
                }
                if {$side eq {tab}} {
                    dict set model $source parent {}
                } else {
                    my ValidatePlacement $model $target $side
                    my ModelAttach model $source $target $side
                }
                my ModelCollapse model replacements $parent
            }
            swap {
                lassign $args a b
                if {$a eq $b} {
                    return
                }
                foreach leaf [list $a $b] {
                    if {[my constraints $leaf -nomove]} {
                        my ConstraintError $leaf -nomove {swap would move protected content}
                    }
                }
                set fa [dict get $model $a widget]
                dict set model $a widget [dict get $model $b widget]
                dict set model $b widget $fa
            }
            clear {
                my ModelDrop model [dict get $Roots [my ActivePage]]
            }
            retain {
                set parent [dict get $model $id parent]
                if {$parent eq {}} {
                    return
                }
                foreach sibling [dict get $model $parent children] {
                    if {$sibling ne $id} {
                        my ModelDrop model $sibling
                    }
                }
                dict set model $parent children [list $id]
                my ModelCollapse model replacements $parent
            }
            remove - undock - hide {
                if {($operation eq {hide}) && [my constraints $id -nohide]} {
                    my ConstraintError $id -nohide {hiding is disabled}
                }
                if {[dict exists $floats $id]} {
                    if {$operation ne {hide}} {
                        dict unset floats $id
                    }
                } else {
                    if {$operation eq {undock}} {
                        if {[my constraints $id -noundock]} {
                            my ConstraintError $id -noundock {undocking is disabled}
                        }
                    }
                    if {$operation in {hide undock}} {
                        dict set floats @floating [dict create frame [dict get $model $id widget]]
                    }
                    set parent [dict get $model $id parent]
                    my ModelDrop model $id
                    if {$parent ne {}} {
                        my UnlinkChild model $parent $id
                        my ModelCollapse model replacements $parent
                    }
                }
            }
            dock {
                lassign $args token side target replace
                set source [my ModelLeaf model {} [dict get $floats $token frame]]
                dict unset floats $token
                if {$replace} {
                    my ModelDrop model $target
                } elseif {$side ne {tab}} {
                    my ValidatePlacement $model $target $side
                    my ModelAttach model $source $target $side
                }
            }
            default {
                return -code error "unknown planned operation '$operation'"
            }
        }
        set surviving {}
        dict for {node data} $model {
            if {[dict get $data type] eq {leaf}} {
                dict set surviving [dict get $data widget] 1
            }
        }
        dict for {token data} $floats {
            dict set surviving [dict get $data frame] 1
        }
        dict for {node data} $Nodes {
            if {[dict get $data type] eq {leaf}} {
                set frame [dict get $data widget]
                if {![dict exists $surviving $frame]} {
                    my CheckDestroy $node leaf $frame
                }
            } elseif {![dict exists $model $node]} {
                my CheckDestroy $node split {}
            }
        }
        dict for {token data} $Floating {
            set frame [dict get $data frame]
            if {![dict exists $surviving $frame]} {
                my CheckDestroy $token floating $frame
            }
        }
        if {($operation eq {remove}) && [dict exists $Hidden $id]} {
            my CheckDestroy $id hidden $id
        }
        my ValidateLimits $model $NodeRules $replacements
    }
    method ActionAllowed {id action} {
        # Tests a header or native-close action against the same command preflight.
        #  id - Leaf or floating token.
        #  action - dock, undock, delete, lock, or unlock.
        # Returns: Boolean. Unexpected implementation errors remain errors.
        if {$action eq {add}} {
            return [expr {[llength [my AddChoices $id 1]] != 0}]
        }
        if {$action eq {none}} {
            return 0
        }
        if {$action in {lock unlock}} {
            return 1
        }
        set op [expr {$action in {delete destroy} ? {remove} : $action}]
        set args [list $id]
        if {$op eq {dock}} {
            lappend args {*}[my DockDestination $id {}]
        }
        if {[catch {my ValidateOperation $op {*}$args} message options]} {
            if {[lrange [dict get $options -errorcode] 0 1] eq {SPLITLAYOUT CONSTRAINT}} {
                return 0
            }
            return -options $options $message
        }
        return 1
    }
    method HasResizeLocks {} {
        # Reports whether managed sash gestures must avoid native neighbor-pushing behavior.
        # Returns: Boolean; explicit false settings do not activate constrained live dragging.
        foreach rules [list $NodeRules $ContentRules] {
            dict for {id settings} $rules {
                if {[dict exists $settings -noresize] && [dict get $settings -noresize]} {
                    return 1
                }
            }
        }
        return 0
    }
    method SubtreeResizeLocked {id} {
        # Determines whether changing this subtree's outer allocation would resize protected content.
        #  id - Existing node.
        # Returns: Boolean. Used for sash allocation, not for structural movement.
        if {[my constraints $id -noresize]} {
            return 1
        }
        foreach child [my children $id] {
            if {[my SubtreeResizeLocked $child]} {
                return 1
            }
        }
        return 0
    }
    method SashLocked {id sash} {
        # Tests the two adjacent subtree allocations affected by a sash.
        #  id - Split identifier.
        #  sash - Sash index.
        # Returns: Boolean; a split's own flag does not lock its internal sashes.
        set children [my children $id]
        expr {[my SubtreeResizeLocked [lindex $children $sash]] ||\
                      [my SubtreeResizeLocked [lindex $children [expr {$sash+1}]]]}
    }
    method ValidateResize {id values} {
        # Rejects changed split proportions when a descendant allocation is protected.
        #  id - Split being configured.
        #  values - Valid normalized proportions.
        #
        # Identical stored proportions are a no-op. A split's own flag permits internal resizing; descendant flags
        # conservatively reject the entire proportions update, since native minimum fitting may affect other panes.
        # Returns: Nothing, or a constraint error.
        if {$values eq [dict get $Nodes $id proportions]} {
            return
        }
        foreach child [my children $id] {
            if {[my SubtreeResizeLocked $child]} {
                my ConstraintError $child -noresize {proportion changes could resize a protected descendant}
            }
        }
    }

    ### Minimum size methods
    method SashThickness {id} {
        # Measures the active ttk sash layout without mapping or resizing a pane.
        #  id - Split identifier.
        #
        # An unmanaged ttk label measures the same sublayout as the native panedwindow. It is owned by that split and
        # disappears with it. No style definitions are changed; custom themes and Tk scaling are respected.
        # Returns: Sash thickness in pixels.
        set pw [my panedwindow $id]
        set horizontal [expr {[dict get $Nodes $id orient] eq {horizontal}}]
        set style [$pw cget -style]
        if {$style eq {}} {
            set style TPanedwindow
        }
        append style [expr {$horizontal ? {.Vertical.Sash} : {.Horizontal.Sash}}]
        set probe $pw.minimumMeasure
        if {![winfo exists $probe]} {
            ttk::label $probe -style $style
        }
        if {[$probe cget -style] ne $style} {
            $probe configure -style $style
        }
        return [expr {$horizontal ? [winfo reqwidth $probe] : [winfo reqheight $probe]}]
    }
    method RefreshMinimums {} {
        # Reapplies constraints after content minima, decoration, or theme geometry changes.
        #
        # Split changes are coalesced at idle. Only managed floating windows receive wm minsize;
        # the application's owner toplevel is never constrained by this manager.
        # Returns: Nothing.
        if {$Closing || ![dict size $Roots]} {
            return
        }
        dict for {id data} $Floating {
            set frame [dict get $data frame]
            if {[dict exists $Minimums $frame]} {
                wm minsize $frame {*}[my requiredsize $id]
            }
        }
        if {![dict size $Minimums]} {
            return
        }
        dict for {id data} $Nodes {
            if {[dict get $data type] eq {split}} {
                my Schedule $id
            }
        }
    }
    method AllocateMinimums {total weights minima} {
        # Allocates integer pane extents subject to minima and preferred proportions.
        #  total - Available content pixels, excluding sashes.
        #  weights - Positive preferred pane fractions.
        #  minima - Nonnegative minimum pane extents.
        #
        # Repeatedly freezes panes whose preferred share is below their minimum. If space is insufficient,
        # compresses minima proportionally. Cumulative rounding preserves the available total exactly.
        # Returns: Integer pane extents in input order.
        set total [expr {max(0,$total)}]
        set sum 0
        foreach value $minima {
            incr sum $value
        }
        set sizes [lrepeat [llength $weights] 0]
        if {$sum > $total} {
            foreach value $minima {
                lappend compressed [expr {double($total)*$value/$sum}]
            }
            set sizes $compressed
        } else {
            set remaining $total
            set active {}
            for {set i 0} {$i < [llength $weights]} {incr i} {
                lappend active $i
            }
            while {[llength $active]} {
                set weight 0.0
                foreach i $active {
                    set weight [expr {$weight+[lindex $weights $i]}]
                }
                set frozen {}
                foreach i $active {
                    if {$remaining*[lindex $weights $i]/$weight < [lindex $minima $i]} {
                        lappend frozen $i
                    }
                }
                if {![llength $frozen]} {
                    foreach i $active {
                        lset sizes $i [expr {$remaining*[lindex $weights $i]/$weight}]
                    }
                    break
                }
                foreach i $frozen {
                    lset sizes $i [lindex $minima $i]
                    incr remaining -[lindex $minima $i]
                    set active [lsearch -all -inline -not -exact $active $i]
                }
            }
        }
        set result {}
        set sum 0.0
        set previous 0
        foreach size $sizes {
            set sum [expr {$sum+$size}]
            set end [expr {round($sum)}]
            lappend result [expr {$end-$previous}]
            set previous $end
        }
        return $result
    }
    method PaneMinimums {id} {
        # Collects child minima along a split's axis.
        #  id - Split identifier.
        # Returns: Minimum extents in pane order.
        set axis [expr {[dict get $Nodes $id orient] eq {horizontal} ? 0 : 1}]
        set result {}
        foreach child [my children $id] {
            lappend result [lindex [my requiredsize $child] $axis]
        }
        return $result
    }
    method ConstrainSash {id sash target} {
        # Clamps a requested sash position to its adjacent panes' current feasible minima.
        #  id - Split identifier.
        #  sash - Zero-based sash index.
        #  target - Requested native sash coordinate.
        #
        # In undersized layouts, proportional compressed minima become the temporary limits.
        # Returns: A feasible native sash coordinate.
        if {![dict size $Minimums]} {
            return $target
        }
        set pw [my panedwindow $id]
        set gap [my SashThickness $id]
        set minima [my PaneMinimums $id]
        set available [expr {max(0,[my Extent $id]-([llength $minima]-1)*$gap)}]
        set sum 0
        foreach value $minima {
            incr sum $value
        }
        if {$sum > $available} {
            set minima [my AllocateMinimums $available [dict get $Nodes $id proportions] $minima]
        }
        set start [expr {$sash ? [$pw sashpos [expr {$sash-1}]]+$gap : 0}]
        set end [expr {$sash < [llength $minima]-2 ? [$pw sashpos [expr {$sash+1}]] : [my Extent $id]}]
        set lower [expr {$start+[lindex $minima $sash]}]
        set upper [expr {$end-$gap-[lindex $minima [expr {$sash+1}]]}]
        return [expr {max($lower,min($upper,$target))}]
    }

    ### Docking and floating window methods
    method UnusedVacancy {id} {
        # Determines whether a reserved root can be discarded when its content returns.
        #  id - Logical node identifier.
        #
        # Returns: True for an untouched placeholder leaf.
        return [expr {[dict exists $Vacancies $id] && ([my type $id] eq {leaf}) &&\
                              ![llength [winfo children [my frame $id]]] && ([my header $id -title] eq {})}]
    }
    method DockDestination {token opts} {
        # Resolves explicit or remembered docking without changing any widgets.
        #  token - Owned floating token.
        #  opts - Parsed destination dictionary, with unprefixed option names.
        # Returns: Side, target, untouched-placeholder replacement boolean, and optional saved division (pane,
        # remainder).
        if {[dict exists $opts placeholder]} {
            return [list right [dict get $opts placeholder] 1 {}]
        }
        set destinations {}
        foreach side {left right top bottom before after tab} {
            if {[dict exists $opts $side]} {
                lappend destinations $side
            }
        }
        if {[llength $destinations] > 1} {
            return -code error {expected at most one docking destination}
        }
        if {$destinations eq {tab}} {
            set page [dict get $opts tab]
            my CheckEmptyTab $page
            return [list tab $page 0 {}]
        }
        set placement [expr {[dict exists $Hidden $token] ? [dict get $Hidden $token] :\
                                     [dict get $Floating $token placement]}]
        set page [dict get $placement page]
        set division {}
        if {![llength $destinations]} {
            set remembered [my RestoreDestination $placement $page]
            if {$remembered ne {}} {
                lassign $remembered side target division
                dict set opts $side $target
                set destinations [list $side]
            }
        }
        set root [dict get $Roots $page]
        if {($root eq {}) && ![llength $destinations]} {
            return [list tab $page 0 {}]
        }
        set replace [expr {![llength $destinations] && [my UnusedVacancy $root]}]
        set side right
        set target $root
        if {[llength $destinations]} {
            set side [lindex $destinations 0]
            set target [my Check [dict get $opts $side]]
        }
        if {($side in {before after}) && ([my parent $target] eq {})} {
            return -code error {cannot dock beside root; use an edge destination}
        }
        return [list $side $target $replace $division]
    }
    method FloatingToken {frame} {
        # Finds the floating token associated with a retained frame.
        #  frame - Exact content frame pathname.
        # Returns: The token, or an empty string when the frame is not floating.
        dict for {token data} $Floating {
            if {[dict get $data frame] eq $frame} {
                return $token
            }
        }
        return {}
    }
    method FloatingFrame {id} {
        # Validates a floating token and returns its retained content frame.
        #  id - Floating token owned by this manager.
        #
        # Widget paths, stale tokens, and tokens belonging to another manager are rejected.
        # Returns: The existing content frame pathname.
        if {![dict exists $Floating $id]} {
            return -code error "unknown floating content '$id'"
        }
        return [dict get $Floating $id frame]
    }
    method BindingSnapshot {frame} {
        # Collects binding-tag lists in a content subtree before changing its toplevel.
        #  frame - Root content frame.
        #
        # Explicit lists can equal the defaults, so inspect all widgets. RetargetBindings avoids assigning tags when
        # Tk has already updated them automatically.
        # Returns: A dictionary mapping widget paths to their bindtag lists.
        set result {}
        set pending [list $frame]
        while {[llength $pending]} {
            set path [lindex $pending end]
            set pending [lrange $pending 0 end-1]
            set tags [bindtags $path]
            if {$path eq $frame} {
                # SyncLeafPanel and SyncFloatingGrip install the observer for the new role.
                foreach tag [list ${Tag}LeafFocus ${Tag}LeafClickFocus] {
                    set tags [lsearch -all -inline -not -exact $tags $tag]
                }
            }
            dict set result $path $tags
            lappend pending {*}[winfo children $path]
        }
        return $result
    }
    method RetargetBindings {snapshot from to {saved {}}} {
        # Retargets explicit toplevel bindtags without rewriting application binding scripts.
        #  snapshot - Bindtags collected before the transition.
        #  from - Previous toplevel pathname.
        #  to - New toplevel pathname.
        #  saved - Optional undock changes, used to restore unchanged custom lists exactly on docking.
        #
        # Application changes made while floating are preserved except for the obsolete toplevel tag. Widget tags
        # themselves are retained, and a content-frame widget tag is not duplicated when it becomes a toplevel.
        # Returns: A dictionary of original and adjusted lists for restoration on docking.
        set changes {}
        dict for {path tags} $snapshot {
            if {![winfo exists $path]} {
                continue
            }
            if {[dict exists $saved $path] && ($tags eq [lindex [dict get $saved $path] 1])} {
                set adjusted [lindex [dict get $saved $path] 0]
            } elseif {($path eq $from) && ($tags eq [list $path [winfo class $path] all])} {
                # A former toplevel's default list gains its containing toplevel on docking.
                set adjusted [list $path [winfo class $path] $to all]
            } else {
                set adjusted {}
                foreach tag $tags {
                    if {($tag eq $from) && ($tag ne $path)} {
                        if {$to ne $path} {
                            lappend adjusted $to
                        }
                    } else {
                        lappend adjusted $tag
                    }
                }
            }
            if {[bindtags $path] ne $adjusted} {
                bindtags $path $adjusted
                dict set changes $path [list $tags $adjusted]
            }
        }
        return $changes
    }
    method RememberPlacement {id} {
        # Records sibling anchors and orientation before removing a docked leaf.
        #  id - Leaf to undock.
        #
        # Candidates are tried nearest first within the original page.
        # Returns: Parent, ordered sibling anchors, and (for a non-root leaf) grandparent and saved division.
        set parent [my parent $id]
        set page [my NodePage $id]
        if {$parent eq {}} {
            return [dict create page $page parent {} anchors {}]
        }
        set siblings [my children $parent]
        set at [lsearch -exact $siblings $id]
        set horizontal [expr {[dict get $Nodes $parent orient] eq {horizontal}}]
        set result {}
        for {set distance 1} {$distance < [llength $siblings]} {incr distance} {
            set next [expr {$at+$distance}]
            set previous [expr {$at-$distance}]
            if {$next < [llength $siblings]} {
                lappend result [list [lindex $siblings $next] [expr {$horizontal ? {left} : {top}}]]
            }
            if {$previous >= 0} {
                lappend result [list [lindex $siblings $previous] [expr {$horizontal ? {right} : {bottom}}]]
            }
        }
        set weights [dict get $Nodes $parent proportions]
        # Summing preserves a small remainder even when the largest share rounds to 1.0.
        set other [::tcl::mathop::+ {*}[lreplace $weights $at $at]]
        return [dict create page $page parent $parent grandparent [my parent $parent] anchors $result\
                        division [list [lindex $weights $at] $other]]
    }
    method RestoreDestination {placement page} {
        # Finds the first surviving sibling position saved during undocking.
        #  placement - Docked position saved before hiding or undocking.
        #  page - Current page corresponding to the saved position.
        #
        # Node identity denotes a layout position, so swapping its content does not change the anchor. A node
        # converted to a split remains an anchor for that whole split. Removed anchors are skipped.
        # Returns: Edge and target, plus the saved division in the original or collapsed split. Empty if no anchor
        # survives.
        foreach candidate [dict get $placement anchors] {
            lassign $candidate anchor side
            if {[dict exists $Nodes $anchor] && ([my NodePage $anchor] eq $page)} {
                set parent [dict get $placement parent]
                set current [my parent $anchor]
                if {($current eq $parent) || (![dict exists $Nodes $parent] &&\
                                                      ($current eq [dict get $placement grandparent]))} {
                    return [list $side $anchor [dict get $placement division]]
                }
                return [list $side $anchor]
            }
        }
        return {}
    }
    method FloatingGeometry {frame} {
        # Builds a default window geometry from the retained content frame.
        #  frame - Content frame to promote.
        # Returns: Tk geometry string including the screen position.
        set width [expr {max(1,[winfo width $frame])}]
        set height [expr {max(1,[winfo height $frame])}]
        return ${width}x${height}+[winfo rootx $frame]+[winfo rooty $frame]
    }
    method MakeFloating {frame placement title geometry onclose} {
        # Promotes a content frame and registers it with the layout manager.
        #  frame - Content frame detached from its geometry manager.
        #  placement - Saved docking position.
        #  title - Native window title.
        #  geometry - Tk window geometry.
        #  onclose - Native close policy.
        # Returns: New floating token.
        set top [winfo toplevel $frame]
        set tags [my BindingSnapshot $frame]
        wm manage $frame
        wm title $frame $title
        wm geometry $frame $geometry
        set token ${W}#f[incr Serial]
        set changed [my RetargetBindings $tags $top $frame]
        dict set Floating $token [dict create frame $frame onclose $onclose bindings $changed placement $placement]
        try {
            bindtags $frame [linsert [bindtags $frame] 1 ${Tag}Floating]
            wm protocol $frame WM_DELETE_WINDOW [namespace code [list my FloatingClose $token]]
            my SyncFloatingGrip $token
        } on error {message options} {
            my UnmanageFloating $token $frame
            dict unset Floating $token
            return -options $options $message
        }
        return $token
    }
    method SetFloatingState {frame state} {
        # Applies the native window state after the floating frame has been registered.
        #  frame - Promoted content frame.
        #  state - Normal, zoomed, iconic or withdrawn.
        if {$state in {normal zoomed}} {
            # A newly promoted labelframe can still lack its native wrapper until raised.
            wm deiconify $frame
            raise $frame
        }
        if {$state ne {normal}} {
            wm state $frame $state
        }
    }
    method FloatingClose {id} {
        # Handles the native close button according to the floating record's close policy.
        #  id - Floating token, possibly already expired during teardown.
        #
        # Returns: Nothing. Constraints may refuse either action, leaving the window open without a background error.
        if {$Closing || ![dict exists $Floating $id]} {
            return
        }
        set action [expr {[dict get $Floating $id onclose] eq {dock} ? {dock} : {delete}}]
        if {![my ActionAllowed $id $action]} {
            return
        }
        if {$action eq {dock}} {
            my dock $id
        } else {
            my remove $id
        }
        return
    }
    method FloatingDestroyed {path} {
        # Removes a floating record when its frame is destroyed outside the manager API.
        #  path - Widget reported by Destroy; descendant events are ignored.
        #
        # Returns: Nothing.
        if {$Closing} {
            return
        }
        set token [my FloatingToken $path]
        if {$token ne {}} {
            dict unset Floating $token
        }
    }
    method FloatingPosition {frame geometry} {
        # Converts a floating window's WM geometry position into absolute screen coordinates.
        #  frame - Floating content frame.
        #  geometry - Geometry returned by wm geometry, including size and position.
        #
        # Each position has an anchor sign and a separately signed offset. For example, +-32 means an absolute
        # negative coordinate, whereas -32 means an offset from the opposite screen edge. Keep these distinct.
        # Unrecognized forms use the current client origin rather than leaving gesture state incomplete.
        # Returns: Screen x and y coordinates for the start of a floating drag.
        if {![regexp {^[0-9]+x[0-9]+([+-])(-?[0-9]+)([+-])(-?[0-9]+)$} $geometry -> xs x ys y]} {
            return [list [winfo rootx $frame] [winfo rooty $frame]]
        }
        if {$xs eq {-}} {
            set x [expr {[winfo screenwidth $frame]-[winfo width $frame]-$x}]
        }
        if {$ys eq {-}} {
            set y [expr {[winfo screenheight $frame]-[winfo height $frame]-$y}]
        }
        return [list $x $y]
    }

    ### Appearance and border methods
    method AppearanceValue {group key value} {
        # Validate one key using the same schema for resource and explicit values.
        lassign [dict get $::splitlayout::appearanceResources $group $key] resource type fallback choices
        switch $type {
            optionalcolor -
            color {
                if {($type eq {optionalcolor}) && ($value eq {})} {
                    return {}
                }
                if {[catch {winfo rgb $W $value}]} {
                    return -code error "invalid color for -$group $key: '$value'"
                }
            }
            boolean {
                if {![string is boolean -strict $value]} {
                    return -code error "expected boolean for -$group $key"
                }
                return [expr {!!$value}]
            }
            depth {
                if {$value eq {}} {
                    return
                }
                if {![string is entier -strict $value] || $value < 0} {
                    return -code error "expected a nonnegative integer or empty for -$group $key"
                }
                return [expr {$value + 0}]
            }
            buttons {
                return [my CheckButtons $value]
            }
            image {
                if {($value ne {}) && [catch {image type $value}]} {
                    return -code error "unknown Tk image '$value'"
                }
            }
            enum {
                if {$value ni $choices} {
                    return -code error "expected -$group $key to be one of: $choices"
                }
            }
            positive -
            nonnegative {
                set minimum [expr {$type eq {positive} ? 1 : 0}]
                if {![string is entier -strict $value] || ($value < $minimum) || ($value > 2147483647)} {
                    return -code error "expected integer pixels from $minimum to 2147483647 for -$group $key"
                }
                return [expr {$value+0}]
            }
        }
        return $value
    }
    method AppearanceDefaults {group} {
        # Resolves theme-dependent defaults without storing theme colors in pane overrides.
        #  group - Appearance dictionary with theme-dependent settings.
        # Returns: Current effective manager defaults for the group.
        set result [dict get $Settings $group]
        if {$group in {dockopts sashpreviewopts}} {
            if {[dict get $result -color] eq {theme}} {
                set color [ttk::style configure SplitlayoutPreview.TFrame -background]
                if {$color eq {}} {
                    set color [expr {$group eq {dockopts} ? {#448aff} : {#606060}}]
                }
                dict set result -color $color
            }
            return $result
        }
        if {$group eq {headeropts}} {
            if {[dict get $result -separatorcolor] eq {theme}} {
                dict set result -separatorcolor [ttk::style configure SplitlayoutHeader.TSeparator -background]
            }
            return $result
        }
        if {$group eq {structureopts}} {
            foreach {key option fallback} {
                -background  -background  {}
                -color       -bordercolor #909090
                -activecolor -activecolor #448aff
            } {
                if {[dict get $result $key] ne {theme}} {
                    continue
                }
                set color [ttk::style configure SplitlayoutStructure.TFrame $option]
                if {$color eq {}} {
                    set color $fallback
                    if {$key eq {-background}} {
                        set color [my HullBackground]
                    }
                }
                dict set result $key $color
            }
            return $result
        }
        if {[dict get $result -background] eq {theme}} {
            set background [ttk::style configure SplitlayoutLeaf.TFrame -background]
            if {$background eq {}} {
                set background [my HullBackground]
            }
            dict set result -background $background
        }
        # Only opt in to colored borders on this specific style. Some themes set a global border color.
        set border [ttk::style configure SplitlayoutLeaf.TFrame -bordercolor]
        if {[dict get $result -relief] eq {theme}} {
            dict set result -relief [expr {$border eq {} ? "solid" : "flat"}]
        }
        if {[dict get $result -color] eq {theme}} {
            if {$border eq {}} {
                set border #909090
            }
            dict set result -color $border
        }
        if {[dict get $result -focuscolor] eq {theme}} {
            set focus [ttk::style configure SplitlayoutLeaf.TFrame -focuscolor]
            if {$focus eq {}} {
                set focus #448aff
            }
            dict set result -focuscolor $focus
        }
        return $result
    }
    method CreatePreview {kind path group args} {
        # Creates a preview surface and keeps its color current during a gesture.
        #  kind - Tk frame or toplevel command.
        #  path - Preview widget pathname.
        #  group - dockopts or sashpreviewopts.
        #  args - Additional widget options.
        $kind $path -background [dict get [my AppearanceDefaults $group] -color] -takefocus 0 {*}$args
        bind $path <<ThemeChanged>> [namespace code [list my RefreshPreview $path $group]]
    }
    method RefreshPreview {path group} {
        # Recolors an existing preview without changing its geometry or the current grab.
        #  path - Preview widget pathname.
        #  group - dockopts or sashpreviewopts.
        $path configure -background [dict get [my AppearanceDefaults $group] -color]
    }
    method SetContentBackground {id frame color} {
        # Update the content color without repainting a floating frame's native border.
        #  id - Docked leaf, floating token or hidden frame.
        #  frame - Retained content frame.
        #  color - Resolved background color.
        if {[dict exists $Floating $id leafbackground]} {
            dict set Floating $id leafbackground $color
        } elseif {[$frame cget -background] ne $color} {
            $frame configure -background $color
        }
    }
    method RefreshPageBackgrounds {} {
        # Match the hull behind the pane hierarchy on both selected and inactive pages.
        if {($Book eq {}) || ![winfo exists $Book]} {
            return
        }
        set background [my HullBackground]
        if {$TabManagement eq {independent}} {
            $Book.body configure -background $background
        }
        foreach page [$Book tabs] {
            if {[$page cget -background] ne $background} {
                $page configure -background $background
            }
            set body [my PageBody $page]
            if {($body ne $page) && ([$body cget -background] ne $background)} {
                $body configure -background $background
            }
        }
    }
    method RefreshContentBackgrounds {} {
        # Refresh retained content, including hidden frames and leaves without wrappers.
        set background [dict get [my AppearanceDefaults leafopts] -background]
        foreach id [my panes] {
            set frame [my frame $id]
            my SetContentBackground $id $frame [dict getdef $LeafOptions $frame -background $background]
        }
    }
    method RefreshTheme {} {
        # Refresh classic pane decorations in place, including floating and headerless panes.
        if {$Closing} {
            return
        }
        my RefreshPageBackgrounds
        my RefreshContentBackgrounds
        my HighlightSplit [dict getdef $Dock target {}] 1
        dict for {id panel} $Panels {
            set pane [dict get $panel pane]
            set leaf [my LeafSettings [my frame $id]]
            if {![dict get $leaf -border]} {
                $pane configure -background [my HullBackground]
            }
            my ApplyLeafBorder $pane $leaf
        }
        dict for {token data} $Floating {
            set frame [dict get $data frame]
            my ApplyLeafBorder $frame [my LeafSettings $frame]
        }
        my RefreshHeaders
    }
    method HullBackground {} {
        # Returns the current hull background for classic wrapper frames.
        set style [$Hull cget -style]
        if {$style eq {}} {
            set style TFrame
        }
        return [ttk::style lookup $style -background {} #d9d9d9]
    }
    method SetAppearance {group value} {
        # Validates and applies an appearance dictionary without creating option instances.
        #  group - Appearance dictionary name.
        #  value - Dictionary of keys to override; unspecified keys retain current values.
        #
        # On first assignment, query the hull's option database using package-specific resource names and classes.
        # Explicit keys override database defaults before validation. Built-in defaults also survive option clear.
        # Validation completes before cancellation or mutation. Background-only edits preserve gestures. Structure
        # changes rebuild geometry with retained proportions. Setting unchanged values has no effect.
        # Returns: Nothing.
        set schema [dict get $::splitlayout::appearanceResources $group]
        set candidate {}
        if {[dict exists $Settings $group]} {
            set candidate [dict get $Settings $group]
        } else {
            if {$group eq {headeropts}} {
                option add *splitlayoutHeaderButtons [lindex [dict get $schema -buttons] 2] 0
            }
            dict for {key spec} $schema {
                lassign $spec resource type fallback
                set initial [option get $W $resource [string toupper $resource 0 0]]
                if {($initial eq {}) && ($key ne {-buttons})} {
                    set initial $fallback
                }
                dict set candidate $key $initial
            }
        }
        dict for {key setting} $value {
            if {![dict exists $schema $key]} {
                return -code error "unknown -$group key '$key'"
            }
            dict set candidate $key $setting
        }
        dict for {key setting} $candidate {
            if {($setting eq {theme}) && ([lindex [dict get $schema $key] 2] eq {theme})} {
                continue
            }
            dict set candidate $key [my AppearanceValue $group $key $setting]
        }
        if {[dict exists $Settings $group] && ($candidate eq [dict get $Settings $group])} {
            return
        }
        set backgroundChanged [expr {($group eq {leafopts}) && [dict size $Roots] &&
                ([dict get $Settings $group -background] ne [dict get $candidate -background])}]
        set colorOnly [expr {$backgroundChanged && ([dict remove [dict get $Settings $group] -background] eq
                [dict remove $candidate -background])}]
        if {!$colorOnly} {
            my CancelDrag
            if {($group in {structureopts leafopts}) && [dict size $Roots]} {
                my CaptureAll
            }
        }
        dict set Settings $group $candidate
        if {$backgroundChanged} {
            my RefreshContentBackgrounds
            if {$colorOnly} {
                return
            }
        }
        if {($group eq {buttonimages}) && [dict size $Roots]} {
            if {($Book eq {}) && [winfo exists $W.tabAdd]} {
                my StyleTabAdd $W.tabAdd
            }
            my SyncTabClose
            my ScheduleTabAdd
            my RefreshHeaders
        }
        if {$group eq {headeropts}} {
            if {[dict size $Roots]} {
                my RefreshHeaders
            }
        }
        if {($group in {structureopts leafopts}) && [dict size $Roots]} {
            my Rebuild
        }
        return
    }
    method RemoveBorder {id} {
        # Destroys the optional split border and removes its widget record.
        #  id - Node identifier.
        if {[dict exists $Borders $id]} {
            destroy [dict get $Borders $id]
            dict unset Borders $id
        }
    }
    method SyncBorders {nodes} {
        # Synchronizes optional split outlines after all geometry widgets have been detached.
        #
        # Wrappers are hull children, just like native panedwindows and content frames. The configured outline width
        # plus inner spacing separates nested regions without changing widget ancestry.
        # Returns: Nothing.
        dict for {id data} $nodes {
            if {[dict get $data type] ne {split}} {
                continue
            }
            if {!$Structure} {
                my RemoveBorder $id
                continue
            }
            if {![dict exists $Borders $id]} {
                set border [frame $W.outline[incr Serial] -borderwidth 0 -takefocus 0]
                dict set Borders $id $border
            }
        }
        my HighlightSplit {} 1
    }
    method HighlightSplit {target {refresh 0}} {
        # Highlights the receiving split while retaining all other structure outlines.
        #  target - Docking destination dictionary, or empty to clear the highlight.
        #  refresh - Apply padding background and outline width after creation or a theme change.
        #
        # A perpendicular edge move highlights the current enclosing group, which the move will subdivide.
        # Returns: Nothing.
        if {![dict size $Borders]} {
            return
        }
        set settings [my AppearanceDefaults structureopts]
        set receiver {}
        if {($target ne {}) && ([dict get $target op] ne {undock}) && ([dict get $target side] ne {tab})} {
            set id [dict get $target target]
            if {[dict get $target kind] eq {outer}} {
                set receiver [dict get $Roots [my ActivePage]]
            } elseif {([my type $id] eq {split}) && ([dict get $target side] ni {before after})} {
                set receiver $id
            } else {
                set receiver [my parent $id]
            }
        }
        dict for {id border} $Borders {
            if {[winfo exists $border]} {
                if {$refresh} {
                    $border configure -background [dict get $settings -background]\
                            -highlightthickness [dict get $settings -borderwidth]
                }
                set color [dict get $settings [expr {$id eq $receiver ? {-activecolor} : {-color}}]]
                $border configure -highlightbackground $color -highlightcolor $color
            }
        }
    }
    method LeafInset {leaf} {
        # Returns the pixels reserved on each edge by the effective leaf decoration.
        #  leaf - Effective leaf settings.
        return [expr {([dict get $leaf -border] ? [dict get $leaf -borderwidth] : 0) +
                      ([dict get $leaf -focusoutline] ? [dict get $leaf -focuswidth] : 0)}]
    }
    method WatchLeafFocus {path leaf} {
        # Observes focus transitions on a content frame or its separate header wrapper.
        #  path - Managed Tk window.
        #  leaf - Effective settings for click focus and outline observation.
        set tags [bindtags $path]
        set updated $tags
        foreach {tag option} [list ${Tag}LeafFocus -focusoutline ${Tag}LeafClickFocus -focusonclick] {
            set index [lsearch -exact $updated $tag]
            if {[dict get $leaf $option] && ($index < 0)} {
                set updated [linsert $updated 0 $tag]
            } elseif {![dict get $leaf $option] && ($index >= 0)} {
                set updated [lreplace $updated $index $index]
            }
        }
        if {$updated ne $tags} {
            bindtags $path $updated
        }
    }
    method RefreshLeafFocus {path} {
        # Paints the ring using current keyboard focus, including focus on descendants.
        #  path - Content frame or pane wrapper receiving the focus notification.
        if {$Closing} {
            return
        }
        lassign [my LeafFocusWindows $path] frame pane
        if {$frame eq {}} {
            return
        }
        set leaf [my LeafSettings $frame]
        if {![dict get $leaf -focusoutline]} {
            return
        }
        set color [$pane cget -background]
        if {[my HasPaneFocus $frame $pane]} {
            set color [dict get $leaf -focuscolor]
        }
        if {([$pane cget -highlightbackground] ne $color) || ([$pane cget -highlightcolor] ne $color)} {
            $pane configure -highlightbackground $color -highlightcolor $color
        }
    }
    method LeafFocusWindows {path} {
        # Returns the content frame and the window that displays its outline.
        if {[winfo toplevel $path] eq $path} {
            return [list $path $path]
        }
        set id [my node $path]
        if {$id eq {}} {
            return
        }
        if {![dict exists $Panels $id]} {
            return [list $path $path]
        }
        return [list [my frame $id] [dict get $Panels $id pane]]
    }
    method HasPaneFocus {frame pane} {
        # Tests the live keyboard focus against both branches of a docked pane.
        set top [winfo toplevel $frame]
        set widget [focus -displayof $frame]
        if {($widget eq {}) || ([winfo toplevel $widget] ne $top)} {
            return 0
        }
        while {$widget ne {}} {
            if {($widget eq $frame) || ($widget eq $pane)} {
                return 1
            }
            if {$widget eq $top} {
                break
            }
            set widget [winfo parent $widget]
        }
        return 0
    }
    method FocusClickedPane {path} {
        # Give passive content keyboard focus, preserving an already focused child.
        if {$Closing || ($Dock ne {}) || ("${Tag}LeafClickFocus" ni [bindtags $path])} {
            return
        }
        lassign [my LeafFocusWindows $path] frame pane
        if {($frame ne {}) && ![my HasPaneFocus $frame $pane]} {
            focus $frame
        }
    }
    method ApplyLeafBorder {path leaf} {
        # Applies the independent leaf outline to a pane wrapper or floating content frame.
        #  path - Classic frame or labelframe owned by the manager.
        #
        # Native internal borders reserve space for application geometry without changing widget ancestry.
        # Returns: Nothing.
        $path configure -borderwidth [expr {[dict get $leaf -border] ? [dict get $leaf -borderwidth] : 0}]\
                -relief [dict get $leaf -relief]
        if {[dict get $leaf -border]} {
            $path configure -background [dict get $leaf -color]
        }
        set enabled [dict get $leaf -focusoutline]
        my WatchLeafFocus $path $leaf
        if {$enabled} {
            $path configure -highlightthickness [dict get $leaf -focuswidth]
            my RefreshLeafFocus $path
        }
    }

    ### Header and button methods
    method ContentTitleDestroyed {frame path} {
        # Discards title and minimum-size metadata when its content frame is destroyed.
        #  frame - Content frame associated with this binding.
        #  path - Widget reported by Destroy; child events are ignored.
        #
        # Returns: Nothing.
        if {$frame eq $path} {
            if {!$Closing && [dict exists $ContentRules $frame -nodestroy] && [winfo exists $Book]} {
                foreach page [$Book tabs] {
                    dict set DirtyTabClose $page 1
                }
                if {$HeaderRefresh eq {}} {
                    set HeaderRefresh [after idle [namespace code {my FinishHeaderRefresh}]]
                }
            }
            dict unset Hidden $frame
            dict unset HeaderOptions $frame
            dict unset LeafOptions $frame
            dict unset ContentRules $frame
            if {[dict exists $Minimums $frame]} {
                dict unset Minimums $frame
            }
        }
    }
    method ButtonImage {action} {
        # Resolves an application override or renders the action's built-in SVG in its ttk foreground.
        #  action - Header or notebook button image key.
        # Returns: A Tk image name. Built-ins belong to the manager; overrides belong to the application.
        set image [dict get $Settings buttonimages $action]
        if {($image ne {}) && ![catch {image type $image}]} {
            return $image
        }

        switch $action {
            tabscrollleft -
            tabscrollright -
            tabscrollup -
            tabscrolldown -
            tabadd {
                set color [ttk::style lookup SplitlayoutTabAdd.Toolbutton -foreground {} black]
            }
            tabclose {
                set color [ttk::style lookup TNotebook.Tab -foreground {} black]
            }
            tabclosedisabled {
                set color [ttk::style lookup TNotebook.Tab -foreground disabled #888888]
            }
            default {
                set color [ttk::style configure SplitlayoutHeader.Toolbutton -foreground]
                if {$color eq {}} {
                    set color [ttk::style lookup SplitlayoutHeader.TLabel -foreground {} #606060]
                }
            }
        }
        # Tk accepts platform color names as well as RGB specifications. SVG needs a concrete color.
        lassign [winfo rgb $W $color] red green blue
        set stroke [format "#%02x%02x%02x" [expr {$red >> 8}] [expr {$green >> 8}] [expr {$blue >> 8}]]
        lassign [dict getdef $Icons $action {}] image previous
        if {$stroke eq $previous} {
            return $image
        }
        # Preserve the original pixel footprint at every tk scaling setting.
        set width 12
        set height 12
        switch $action {
            add -
            tabadd {
                set width 15
                set height 7
                set path {M4.5 3.5h6 M7.5 .5v6}
            }
            tabscrollup {
                set path {M2.5 8L6 4.5 9.5 8}
            }
            tabscrolldown {
                set path {M2.5 4L6 7.5 9.5 4}
            }
            tabscrollleft {
                set path {M8 2.5l-3.5 3.5L8 9.5}
            }
            tabscrollright {
                set path {M4 2.5l3.5 3.5L4 9.5}
            }
            delete -
            tabclose -
            tabclosedisabled {
                set path {M2.5 2.5l7 7 M9.5 2.5l-7 7}
            }
            dock {
                set path {M9.5 9.5l-7-7 M2.5 6.5v-4h4}
            }
            undock {
                set path {M2.5 2.5l7 7 M5.5 9.5h4v-4}
            }
            lock -
            unlock {
                # The padlock shows the current state: open when the available action is lock.
                set path {M2.5 5.5h7v5h-7z M6 7.5v1}
                if {$action eq {lock}} {
                    append path { M10.5 5.5v-2a2 2 0 0 0-4 0}
                } else {
                    append path { M3.5 5.5v-2a2.5 2.5 0 0 1 5 0v2}
                }
            }
        }
        set svg [format {<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">
            <path d="%s" fill="none" stroke="%s" stroke-width="1" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>} $width $height $width $height $path $stroke]
        if {$image eq {}} {
            set image [image create photo -format svg -data $svg]
        } else {
            $image configure -data $svg
        }
        dict set Icons $action [list $image $stroke]
        return $image
    }
    method CheckButtons {buttons} {
        # Validate the public button names and return them in the header's display order.
        foreach button $buttons {
            if {$button ni {add lock dock close}} {
                return -code error "unknown header button '$button': expected add, lock, dock or close"
            }
        }
        set result {}
        foreach button {add lock dock close} {
            if {$button in $buttons} {
                lappend result $button
            }
        }
        return $result
    }
    method HeaderSettings {frame} {
        # Resolves the header options for one content frame.
        #  frame - Application content frame.
        #
        # Returns: Dictionary of effective header options.
        set defaults [dict merge {-title {}} [my AppearanceDefaults headeropts]]
        if {[dict exists $HeaderOptions $frame]} {
            return [dict merge $defaults [dict get $HeaderOptions $frame]]
        }
        return $defaults
    }
    method LeafSettings {frame} {
        # Resolves the leaf appearance options for one content frame.
        #  frame - Application content frame.
        #
        # Returns: Dictionary of effective leaf options.
        set defaults [my AppearanceDefaults leafopts]
        if {[dict exists $LeafOptions $frame]} {
            return [dict merge $defaults [dict get $LeafOptions $frame]]
        }
        return $defaults
    }
    method ContentAppearance {group parsed} {
        # Store only explicit keys on the application frame. Validate the entire edit before redrawing.
        set id [dict get $parsed id]
        set frame [my frame $id]
        if {$group eq {header}} {
            upvar 0 HeaderOptions options
            set effective [my HeaderSettings $frame]
        } else {
            upvar 0 LeafOptions options
            set effective [my LeafSettings $frame]
        }
        set updates [dict remove $parsed id option]
        if {[dict exists $parsed option]} {
            if {[dict size $updates]} {
                return -code error "cannot combine a $group query with updates"
            }
            set key [dict get $parsed option]
            if {![dict exists $effective $key]} {
                return -code error "unknown $group option '$key'"
            }
            return [dict get $effective $key]
        }
        if {![dict size $updates]} {
            return $effective
        }
        set overrides {}
        if {[dict exists $options $frame]} {
            set overrides [dict get $options $frame]
        }
        dict for {key value} $updates {
            if {$key eq {title}} {
                dict set overrides -title $value
            } elseif {$value eq {inherit}} {
                dict unset overrides -$key
            } else {
                dict set overrides -$key [my AppearanceValue ${group}opts -$key $value]
            }
        }
        if {($group eq {header}) && [dict exists $updates title]} {
            set old [dict get $effective -title]
            set title [dict get $updates title]
            if {($old ne $title) && ![my ValidateTitle pane $id $old $title]} {
                return $effective
            }
            if {$EditFrame eq $frame} {
                my FinishTitleEdit 0
            }
        }
        if {[dict size $overrides]} {
            dict set options $frame $overrides
        } else {
            dict unset options $frame
        }
        if {$group eq {header}} {
            if {[dict size [dict remove $updates title]]} {
                my CancelDrag
            }
            my RefreshHeaders [list [my HeaderGrip $id]]
            set result [my HeaderSettings $frame]
            if {[info exists title] && ($old ne $title)} {
                my Changed panetitle {} {} node $id frame $frame oldtitle $old title $title
            }
            return $result
        }
        if {[dict exists $updates background]} {
            set leaf [my LeafSettings $frame]
            my SetContentBackground $id $frame [dict get $leaf -background]
            if {[dict size $updates] == 1} {
                return $leaf
            }
        }
        if {[dict exists $Floating $id]} {
            my CancelDrag
            my SyncFloatingGrip $id
            my RefreshHeaders [list [my HeaderGrip $id]]
        } elseif {![dict exists $Hidden $id]} {
            set pages [list [my NodePage $id]]
            my CaptureAll $pages
            my Rebuild $pages
        }
        return [my LeafSettings $frame]
    }
    method HeaderGrip {id} {
        # Returns the docked or floating header canvas for id, or empty when no header exists.
        if {[dict exists $Floating $id grip]} {
            return [dict get $Floating $id grip]
        }
        if {[dict exists $Panels $id]} {
            return [dict get $Panels $id grip]
        }
        return
    }
    method PaneClick {id area gesture button x y} {
        # Reports a completed gesture with pane identity and screen coordinates.
        if {($area eq {header}) && ($gesture eq {primary})} {
            my FocusClickedPane [my frame $id]
        }
        if {![string is integer -strict $button] || ($button <= 0)} {
            set button {}
        }
        event generate $W <<SplitlayoutPaneClick>> -data [dict create id $id frame [my frame $id] area $area\
                                                                  gesture $gesture button $button rootx $x rooty $y]
    }
    method TrackPanePress {x y} {
        # Disarm once the pointer crosses the drag threshold, even if it comes back.
        if {$PanePress eq {}} {
            return
        }
        lassign $PanePress id area surface sx sy
        set distance [expr {max(abs($x-$sx),abs($y-$sy))}]
        if {($distance > 0) && ($distance >= [dict get $Settings dockopts -threshold])} {
            set PanePress {}
        }
    }
    method TakePanePress {x y} {
        # Consume the press if release hits the original surface or its decorative header edge.
        my TrackPanePress $x $y
        set press $PanePress
        set PanePress {}
        if {$press eq {}} {
            return
        }
        lassign $press id area surface
        set hit [winfo containing -displayof $W $x $y]
        if {($hit eq $surface) || (($area eq {header}) &&\
                                           ($hit in [list $surface.separator $surface.separator.edge]))} {
            return $press
        }
    }
    method ApplicationWidgets {id widgets} {
        # Filters the manager's floating header and its space reservation from a widget list.
        #  id - Pane identifier.
        #  widgets - Candidate widget paths inside the pane.
        # Returns: The remaining paths in their original order.
        if {![dict exists $Floating $id grip]} {
            return $widgets
        }
        set decorations [list [dict get $Floating $id grip] [dict getdef $Floating $id reserve {}]]
        return [lmap widget $widgets {
            if {$widget in $decorations} {
                continue
            }
            set widget
        }]
    }
    method EmptyPaneClick {frame target phase button x y} {
        # Track only direct gestures on unpopulated content; floating children share the frame's toplevel bindtag.
        if {$target ne $frame} {
            return
        }
        switch $phase {
            motion {
                my TrackPanePress $x $y
                return
            }
            release {
                set press [my TakePanePress $x $y]
                if {($press eq {}) || ([lindex $press 2] ne $frame)} {
                    return
                }
            }
            default {set PanePress {}}
        }
        set id [my node $frame]
        if {$id eq {}} {
            set id [my FloatingToken $frame]
            if {$id eq {}} {
                return
            }
        }
        set widgets [concat [winfo children $frame] [pack slaves $frame] [grid slaves $frame] [place slaves $frame]]
        if {[llength [my ApplicationWidgets $id $widgets]]} {
            return
        }
        if {$phase eq {press}} {
            set PanePress [list $id empty $frame $x $y]
        } elseif {$phase eq {context}} {
            my PaneClick $id empty context $button $x $y
        } elseif {$id eq [lindex $press 0]} {
            my PaneClick $id empty primary 1 $x $y
        }
    }
    method MakeGrip {grip id} {
        # Creates a rectangular drag header and its configured action buttons.
        #  grip - New canvas pathname.
        #  id - Leaf identifier or floating token.
        #
        # Button widget bindings do not pass through the canvas's widget binding tag.
        # Returns: The grip pathname.
        set header [my HeaderSettings [my frame $id]]
        lassign [my HeaderMetrics $id $grip] height
        set height [expr {$height-2*[dict get $header -borderwidth]}]
        canvas $grip -width 84 -height $height -borderwidth [dict get $header -borderwidth]\
                -relief [dict get $header -relief] -highlightthickness 0 -takefocus 0 -cursor {}
        dict set Headers $grip $id
        bind $grip <<ContextMenu>> [namespace code [list my PaneClick $id header context %b %X %Y]]
        bind $grip <Configure> [namespace code [list my ResizeGrip $grip]]
        bind $grip <ButtonPress-1> [namespace code [list my DockPress $id %X %Y]]
        bind $grip <Double-ButtonPress-1> [namespace code [list my HeaderDoublePress $id %X %Y]]
        bind $grip <B1-Motion> [namespace code {my DockMotion %X %Y}]
        bind $grip <ButtonRelease-1> [namespace code {my DockRelease %X %Y}]
        bind $grip <Escape> [namespace code {my DockEscape}]
        bind $grip <FocusOut> [namespace code [list my DockFocusOut $grip]]
        bind $grip <Unmap> [namespace code {
            if {![my TabDragging]} {
                my CancelDock
            }
        }]
        bind $grip <Destroy> [namespace code [list my HeaderDestroyed $grip]]
        my DrawGrip $grip
        my SyncHeaderTips [list $grip]
        return $grip
    }
    method LockButtonSides {id} {
        # Computes the edges blocked by a lock-button click without changing existing constraints.
        #  id - Docked leaf or floating token.
        #
        # Outer uses the immediate parent split, not the root or a pixel hit test. The two perpendicular edges
        # always touch that split boundary; the first/last child also touches the corresponding end edge.
        # Root leaves and floating content have no parent split and therefore use all four edges.
        # Returns: A canonical left/right/top/bottom list, captured only when the button locks content.
        if {($LockButtonMode eq {all}) || [dict exists $Floating $id] || ([my parent $id] eq {})} {
            return {left right top bottom}
        }
        set parent [my parent $id]
        set children [my children $parent]
        set first [expr {[lindex $children 0] eq $id}]
        set last [expr {[lindex $children end] eq $id}]
        set sides {}
        if {[dict get $Nodes $parent orient] eq {horizontal}} {
            if {$first} {
                lappend sides left
            }
            if {$last} {
                lappend sides right
            }
            lappend sides top bottom
        } else {
            lappend sides left right
            if {$first} {
                lappend sides top
            }
            if {$last} {
                lappend sides bottom
            }
        }
        return $sides
    }
    method AddChoices {leaf {firstOnly 0}} {
        # Enumerates permitted placements from the clicked leaf to its page root.
        #  leaf - Docked leaf whose header opened the menu.
        #  firstOnly - Stop after finding one permitted placement.
        #
        # Returns: A list of target and side pairs in menu order.
        if {![dict exists $Nodes $leaf] || ([dict get $Nodes $leaf type] ne {leaf})} {
            return
        }
        set remaining [dict get [my HeaderSettings [my frame $leaf]] -adddepth]
        set choices {}
        for {set target $leaf} {$target ne {}} {set target [my parent $target]} {
            foreach side {left right top bottom} {
                try {
                    my ValidateOperation add $target $side
                } trap {SPLITLAYOUT CONSTRAINT} {} {
                    continue
                }
                lappend choices [list $target $side]
                if {$firstOnly} {
                    return $choices
                }
            }
            if {$remaining ne {}} {
                if {$remaining == 0} {
                    break
                }
                incr remaining -1
            }
        }
        return $choices
    }
    method PostAddMenu {leaf} {
        # Posts the placement menu below the leaf header button.
        #  leaf - Docked leaf identifier.
        set menu [my BuildAddMenu $leaf]
        if {$menu eq {}} {
            return
        }
        set button [winfo parent $menu]
        set x [winfo rootx $button]
        set y [expr {[winfo rooty $button]+[winfo height $button]}]
        set mark $W.addMark$leaf
        if {![llength $MenuPostCommand]} {
            tk_popup $menu $x $y
            # Windows returns after dismissal. X11 uses the menu's Unmap binding.
            if {[tk windowingsystem] eq {win32}} {
                my ClearAddPreview $mark
            }
            return
        }
        set serial [incr AddMenuSerial]
        set AddMenuPosts($menu) $serial
        bind $menu <Destroy> +[list unset -nocomplain [namespace current]::AddMenuPosts($menu)]
        set close [list apply {{ns serial mark menu reason} {
            if {[namespace exists $ns]} {
                namespace eval $ns [list my AddMenuClosed $menu $serial $mark]
            }
        }} [namespace current] $serial $mark]
        try {
            uplevel #0 [list {*}$MenuPostCommand $menu $x $y -onclose $close]
        } on error {message options} {
            {*}$close $menu error
            return -options $options $message
        }
        return
    }
    method AddMenuClosed {menu serial mark} {
        # Clear only the preview belonging to this posting, even when a menu pathname is reused.
        #  menu - Placement menu.
        #  serial - Posting generation.
        #  mark - Base pathname of the preview strips.
        if {[info exists AddMenuPosts($menu)] && $AddMenuPosts($menu) == $serial} {
            unset AddMenuPosts($menu)
            my ClearAddPreview $mark
        }
    }
    method AddPaneTypes {leaf choices} {
        # Queries application pane types for the currently permitted placements.
        #  leaf - Docked leaf whose header opened the menu.
        #  choices - Target and side pairs in menu order.
        # Returns: Dictionary mapping placements to nonempty lists of pane type records.
        set provider $AddPaneChoicesCommand
        set types {}
        foreach choice $choices {
            set items [uplevel #0 [list {*}$provider $W $leaf {*}$choice]]
            foreach item $items {
                if {![dict exists $item label] || ![dict exists $item command] ||
                    ![llength [dict get $item command]]} {
                    return -code error {-addpanechoicescommand expects dictionaries with label and nonempty command}
                }
            }
            if {[llength $items]} {
                dict set types $choice $items
            }
        }
        return $types
    }
    method BuildAddMenu {leaf} {
        # Builds menu entries and preview bindings for each permitted placement.
        #  leaf - Docked leaf identifier.
        #
        # Returns: Menu pathname or empty if no placement is available.
        set choices [my AddChoices $leaf]
        if {![llength $choices]} {
            return
        }
        set types {}
        if {[llength $AddPaneChoicesCommand]} {
            set types [my AddPaneTypes $leaf $choices]
            set choices [dict keys $types]
            if {![llength $choices]} {
                return
            }
        }
        set button [my HeaderGrip $leaf].add
        set menu $button.menu
        set mark $W.addMark$leaf
        destroy $menu
        menu $menu -tearoff 0
        set entries {}
        set previous {}
        foreach choice $choices {
            lassign $choice target side
            if {$target ne $previous} {
                if {$previous ne {}} {
                    $menu add separator
                    lappend entries {}
                }
                if {$target eq $leaf} {
                    set region {this pane}
                } elseif {[my parent $target] eq {}} {
                    set region {whole tab}
                } else {
                    lassign [my ModelStats $Nodes $target] count
                    set region "group ($count panes)"
                }
                set previous $target
            }
            set label [dict get {left {Left of} right {Right of} top Above bottom Below} $side]
            set add [list my AddAt $leaf $target $side]
            if {[dict exists $types $choice]} {
                set sub [menu $menu.types[llength $entries] -tearoff 0]
                foreach item [dict get $types $choice] {
                    $sub add command -label [dict get $item label] -command [namespace code [list {*}$add $item]]
                }
                $menu add cascade -label "$label $region" -menu $sub
                bind $sub <<MenuSelect>> [namespace code [list my AddChoicePreview $sub $mark $choice]]
            } else {
                $menu add command -label "$label $region" -command [namespace code $add]
            }
            lappend entries $choice
        }
        bind $menu <<MenuSelect>> [namespace code [list my AddPreview $menu $mark $entries]]
        bind $menu <Unmap> [list destroy $mark ${mark}Right ${mark}Top ${mark}Bottom]
        bind $menu <Destroy> [bind $menu <Unmap>]
        return $menu
    }
    method AddChoicePreview {menu mark choice} {
        # Keeps the parent placement highlighted while navigating its application choices.
        #  menu - Pane type submenu.
        #  mark - Base pathname of the preview strips.
        #  choice - Parent target and side.
        # X11 can deliver a final selection notification after both menus have unmapped.
        if {[tk windowingsystem] eq {x11} && ![winfo ismapped $menu] && ![info exists AddMenuPosts([winfo parent $menu])]} {
            return
        }
        if {[string is integer -strict [$menu index active]]} {
            my DrawAddPreview $mark {*}$choice
        }
    }
    method ClearAddPreview {mark} {
        # Destroys the four strips that outline a proposed placement.
        #  mark - Base pathname of the preview strips.
        destroy $mark ${mark}Right ${mark}Top ${mark}Bottom
    }
    method AddPreview {menu mark entries} {
        # Outlines the placement of the active menu entry and clears stale previews.
        #  menu - Placement menu.
        #  mark - Base pathname of the preview strips.
        #  entries - Target and side pairs in menu index order, with empty separators.
        set index [$menu index active]
        if {![string is integer -strict $index] || ([lindex $entries $index] eq {})} {
            my ClearAddPreview $mark
            return
        }
        my DrawAddPreview $mark {*}[lindex $entries $index]
    }
    method DrawAddPreview {mark target side} {
        # Draws the half-pane outline for a placement in either level of the Add menu.
        #  mark - Base pathname of the preview strips.
        #  target - Node receiving the proposed pane.
        #  side - Placement edge.
        if {![dict exists $Nodes $target] || ![winfo ismapped [set pane [my widget $target]]]} {
            my ClearAddPreview $mark
            return
        }
        set x [expr {$side eq {right} ? 0.5 : 0.0}]
        set y [expr {$side eq {bottom} ? 0.5 : 0.0}]
        set w [expr {$side in {left right} ? 0.5 : 1.0}]
        set h [expr {$side in {top bottom} ? 0.5 : 1.0}]
        set t [dict get $Settings dockopts -linewidth]
        # Four hull-child strips leave the existing content visible inside the proposed pane.
        set right [expr {$x+$w}]
        set bottom [expr {$y+$h}]
        foreach strip [list [list {} $x $y nw 0 $h $t 0] [list Right $right $y ne 0 $h $t 0]\
                               [list Top $x $y nw $w 0 0 $t] [list Bottom $x $bottom sw $w 0 0 $t]] {
            lassign $strip suffix rx ry anchor rw rh width height
            set path $mark$suffix
            if {![winfo exists $path]} {
                my CreatePreview frame $path dockopts -borderwidth 0
            }
            place $path -in $pane -bordermode outside -relx $rx -rely $ry -anchor $anchor -relwidth $rw -relheight $rh\
                    -width $width -height $height
            raise $path
        }
    }
    method AddAt {leaf target side {item {}}} {
        # Rechecks a menu placement and inserts a new leaf if it is still permitted.
        #  leaf - Docked leaf that opened the menu.
        #  target - Node beside which to insert the pane.
        #  side - Left, right, top or bottom edge of the target.
        #  item - Optional application pane type record with a creation command.
        #
        # Returns: New leaf ID or empty if the placement expired.
        my ClearAddPreview $W.addMark$leaf
        if {[list $target $side] ni [my AddChoices $leaf]} {
            return
        }
        set page [my NodePage $target]
        lassign [my Placement $Nodes $target $side] parent orient before wrap
        my CancelDrag
        my CaptureAll [list $page]
        if {$wrap} {
            lassign [my NewWrapper $target $orient] wrapper pw
            my Detach [my widget $target] $parent
        }
        set new [my NewLeaf $parent]
        if {$wrap} {
            my WrapTarget $new $target $wrapper $pw $orient $before {0.5 0.5}
        } else {
            my InsertSibling $new $target $before
        }
        my Rebuild [list $page]
        set frame [my frame $new]
        my Changed add $new {} page $page target $target side $side
        if {$item ne {} && [winfo exists $frame] && [dict exists $Nodes $new] &&
            [my type $new] eq {leaf} && [my frame $new] eq $frame} {
            uplevel #0 [list {*}[dict get $item command] $W $new $frame]
        }
        return $new
    }
    method HeaderActionName {id button} {
        # Resolves the visible button to its current action before invoking application code.
        switch $button {
            add {
                return addmenu
            }
            lock {
                return [expr {[my constraints $id -locked] ? {unlock} : {lock}}]
            }
            dock {
                return [expr {[dict exists $Floating $id] ? {dock} : {undock}}]
            }
            close {
                return [dict get [my HeaderSettings [my frame $id]] -closeaction]
            }
        }
    }
    method GripAction {id button} {
        # Dispatches an enabled header button through the optional pre-action callback.
        #  id - Docked leaf or floating token.
        #  button - Add, lock, dock or close button.
        set action [my HeaderActionName $id $button]
        set policy [expr {$action eq {addmenu} ? {add} : $action}]
        if {![my ActionAllowed $id $policy]} {
            return
        }
        set frame [my frame $id]
        set data [dict create id $id frame $frame button $button action $action]
        if {[llength $HeaderActionCommand]} {
            set allow [uplevel #0 [list {*}$HeaderActionCommand $W $data]]
            if {![string is boolean -strict $allow]} {
                return -code error {-headeractioncommand must return a boolean}
            }
            if {!$allow || $Closing || ![winfo exists $frame]} {
                return
            }
            # A modal confirmation can process other edits before returning.
            if {[catch {my frame $id} current] || ($current ne $frame) || ([my HeaderGrip $id] eq {}) ||\
                        ($button ni [dict get [my HeaderSettings $frame] -buttons]) ||\
                        ($action ne [my HeaderActionName $id $button]) || ![my ActionAllowed $id $policy]} {
                return
            }
        }
        my CancelDrag
        switch $action {
            addmenu {
                my PostAddMenu $id
            }
            lock -
            unlock {
                if {[my constraints $id -locked]} {
                    my constraints $id -locked false
                } else {
                    my constraints $id -locked true -lockedside [my LockButtonSides $id]
                }
            }
            dock {
                my dock $id
            }
            undock {
                my undock $id
            }
            hide {
                my hide $id
            }
            destroy {
                my remove $id
            }
        }
        if {!$Closing} {
            event generate $W <<SplitlayoutHeaderAction>> -data $data
        }
        return
    }
    method SyncFloatingGrip {id} {
        # Apply the floating border and reserve header space outside the application's geometry managers.
        set data [dict get $Floating $id]
        set frame [dict get $data frame]
        set leaf [my LeafSettings $frame]
        if {[dict get $leaf -border] && ![dict exists $data leafbackground]} {
            dict set Floating $id leafbackground [$frame cget -background]
        } elseif {![dict get $leaf -border] && [dict exists $data leafbackground]} {
            $frame configure -background [dict get $data leafbackground]
            dict unset Floating $id leafbackground
        }
        if {[dict get $leaf -focusoutline] && ![dict exists $data savedhighlight]} {
            foreach option {-highlightthickness -highlightbackground -highlightcolor} {
                dict set Floating $id savedhighlight $option [$frame cget $option]
            }
        } elseif {![dict get $leaf -focusoutline] && [dict exists $data savedhighlight]} {
            $frame configure {*}[dict get $data savedhighlight]
            dict unset Floating $id savedhighlight
        }
        my ApplyLeafBorder $frame $leaf
        if {!$Handles} {
            my RemoveFloatingGrip $id
            return
        }
        if {[dict exists $data grip]} {
            return
        }
        set grip [my MakeGrip $frame.slgrip[incr Serial] $id]
        dict set Floating $id grip $grip
        # Reserve only the header height: a full-width label request would also increase the
        # labelframe's minimum requested width, preventing subsequent shrinking.
        set reserve [ttk::frame $grip-reserve -width 1 -height [lindex [my HeaderMetrics $id $grip] 0]]
        dict set Floating $id reserve $reserve
        $frame configure -labelwidget $reserve
        my DrawGrip $grip
        raise $grip
    }
    method RemoveFloatingGrip {id} {
        # Removes a floating strip before docking or when handles are disabled.
        #  id - Floating token.
        #
        # Returns: Nothing. Application children and their geometry managers are untouched.
        if {![dict exists $Floating $id grip]} {
            return
        }
        set frame [my FloatingFrame $id]
        $frame configure -labelwidget {}
        destroy [dict get $Floating $id grip]
        dict unset Floating $id grip
        if {[dict exists $Floating $id reserve]} {
            destroy [dict get $Floating $id reserve]
            dict unset Floating $id reserve
        }
    }
    method HeaderMetrics {id grip} {
        # Compute one square size for all visible buttons, including both images of each toggle.
        #  id - Content identifier.
        #  grip - Header canvas path, or empty when no header is mapped.
        #
        # Returns: Total header height and inner square side in pixels. Borders lie outside the buttons.
        set font [ttk::style lookup SplitlayoutHeader.TLabel -font]
        if {$font eq {}} {
            set font TkDefaultFont
        }
        set side [expr {max(20,round(14*[tk scaling]),[font metrics $font -linespace]+6)}]
        set frame [my frame $id]
        set header [my HeaderSettings $frame]
        set leaf [my LeafSettings $frame]
        set visible [dict get $header -buttons]
        foreach button {add lock dock close} name {add lock toggle delete}\
                actions {add {lock unlock} {dock undock} delete} {
            if {$button ni $visible} {
                continue
            }
            foreach action $actions {
                set image [my ButtonImage $action]
                set side [expr {max($side,22,[image width $image]+6,[image height $image]+6)}]
            }
            if {($grip ne {}) && [winfo exists $grip.$name]} {
                set side [expr {max($side,[winfo reqwidth $grip.$name],[winfo reqheight $grip.$name])}]
            }
        }
        set borders [expr {[dict get $leaf -border] ? 1 : 2}]
        return [list [expr {$side+$borders*[dict get $header -borderwidth]}] $side]
    }
    method RefreshHeaders {{grips *}} {
        # Redraws the requested headers and coalesces their second pass after ttk updates image geometry.
        #  grips - List of header paths, or * for all registered headers.
        #
        # No nested event loop is used. The idle pass lets headers shrink after large icons are replaced.
        # Returns: Nothing.
        if {$grips eq {*}} {
            set grips [dict keys $Headers]
        }
        foreach grip $grips {
            if {[dict exists $Headers $grip] && [winfo exists $grip]} {
                dict set DirtyHeaders $grip 1
                my DrawGrip $grip
            }
        }
        my SyncHeaderTips $grips
        if {!$Closing && ($HeaderRefresh eq {})} {
            set HeaderRefresh [after idle [namespace code {my FinishHeaderRefresh}]]
        }
    }
    method FinishHeaderRefresh {} {
        # Completes header sizing once pending ttk image and theme requests have settled.
        #
        # Returns: Nothing. Manager destruction cancels this callback.
        set HeaderRefresh {}
        if {$Closing} {
            return
        }
        my UpdateTabClose [dict keys $DirtyTabClose]
        set DirtyTabClose {}
        set grips [dict keys $DirtyHeaders]
        set DirtyHeaders {}
        foreach grip $grips {
            if {[winfo exists $grip]} {
                my DrawGrip $grip
            }
        }
        my RefreshMinimums
    }
    method ClearHeaderTips {grip} {
        # Removes only this header's Tklib tooltip registrations.
        #  grip - Existing or recently destroyed header pathname.
        #
        # Escapes widget names as literal glob patterns. Never changes Tklib's application-wide enabled state.
        # Returns: Nothing.
        if {!$TooltipReady} {
            return
        }
        foreach path [list $grip $grip.add $grip.lock $grip.toggle $grip.delete] {
            ::tooltip::tooltip clear [regsub -all {[][?*\\]} $path {\\&}]
        }
    }
    method LockTooltip {id} {
        # Describes the lock-button action and the content's current local movement restrictions.
        #  id - Docked leaf or floating token.
        #
        # Stored lockedside values are inactive when locked is false. Other constraints can independently reject
        # an operation, so unlocked describes the explicit movement flag rather than promising an allowed action.
        # Layout movement does not mean moving a floating window on the desktop.
        # Returns: A multiline tooltip; available only through the optional Tklib tooltip integration.
        set settings [my constraints $id]
        set locked [dict get $settings -locked]
        set action [expr {$locked ? {Unlock pane} : {Lock pane}}]
        set movement [expr {[dict get $settings -nomove] ? {locked} : {unlocked}}]
        set undocking [expr {[dict get $settings -noundock] ? {locked} : {unlocked}}]
        set sides [expr {$locked ? [dict get $settings -lockedside] : {}}]
        switch [llength $sides] {
            0 {
                set sides none
            }
            1 {
                set sides [lindex $sides 0]
            }
            default {
                set sides "[join [lrange $sides 0 end-1] {, }] and [lindex $sides end]"
            }
        }
        return [join [list $action "Layout movement: $movement" "Undocking: $undocking"\
                              "Docking sides blocked by locking: $sides"] \n]
    }
    method HandleDragAllowed {id} {
        # Tests whether a header can start a content gesture.
        #  id - Docked leaf or floating token.
        #
        # Floating windows can still be moved on the desktop. For docked content, either layout movement or
        # an allowed undock is sufficient. Destination-specific constraints are checked when hovering a target.
        # Returns: Boolean.
        return [expr {$Handles && ([dict exists $Floating $id] || ![my constraints $id -nomove] ||\
                                           [my ActionAllowed $id undock])}]
    }
    method SyncHandleCursor {grip id} {
        # Updates the header cursor from its permission and gesture state.
        #  grip - Existing header canvas.
        #  id - Docked leaf or floating token.
        #
        # Empty inherits the normal parent cursor. An accepted press closes the hand even before drag activation.
        # The separator inherits from this canvas; action buttons explicitly use the ordinary arrow.
        # Returns: Nothing.
        set state open
        if {![my HandleDragAllowed $id]} {
            $grip configure -cursor {}
        } else {
            if {($Dock ne {}) && ([dict get $Dock grip] eq $grip)} {
                set state [expr {[dict get $Dock active] ? {drag} : {closed}}]
            }
            ::splitlayout::cursors::Apply [info object namespace [self]] $grip $state
        }
        set cursor {}
        if {$state ne {open}} {
            set cursor [$grip cget -cursor]
            set receiver [dict get $Dock receiver]
            if {$receiver ne $grip} {
                $receiver configure -cursor $cursor
            }
        }
        # Tk on Windows refreshes the cursor of the window directly under a stationary pointer.
        foreach path [list $grip.separator $grip.separator.edge] {
            if {[winfo exists $path]} {
                $path configure -cursor $cursor
            }
        }
    }
    method SyncHeaderTips {{grips *}} {
        # Synchronizes handle cursors and applies the tooltip preference using the optional Tklib package.
        #  grips - List of header paths, or * for all registered headers.
        #
        # Missing or incompatible tooltip packages leave headers operational without tooltips.
        # Returns: Nothing.
        if {$grips eq {*}} {
            set grips [dict keys $Headers]
        }
        foreach grip $grips {
            if {![dict exists $Headers $grip] || ![winfo exists $grip]} {
                continue
            }
            set id [dict get $Headers $grip]
            my SyncHandleCursor $grip $id
            if {!$TooltipReady} {
                continue
            }
            my ClearHeaderTips $grip
            if {$Tooltips && (($Dock eq {}) || ([dict get $Dock grip] ne $grip))} {
                set action [expr {[dict exists $Floating $id] ? {Dock} : {Undock}}]
                set hint [expr {[dict exists $Floating $id] ?\
                                        {Drag to move this window or dock it in the layout} :\
                                        {Drag to rearrange this pane or move it outside the layout to undock}}]
                if {[my HandleDragAllowed $id]} {
                    ::tooltip::tooltip $grip $hint
                }
                if {[winfo exists $grip.add]} {
                    ::tooltip::tooltip $grip.add {Add a pane}
                }
                if {[winfo exists $grip.lock]} {
                    ::tooltip::tooltip $grip.lock [my LockTooltip $id]
                }
                if {[winfo exists $grip.toggle]} {
                    ::tooltip::tooltip $grip.toggle $action
                }
                if {![winfo exists $grip.delete]} {
                    continue
                }
                switch [dict get [my HeaderSettings [my frame $id]] -closeaction] {
                    destroy {
                        ::tooltip::tooltip $grip.delete {Delete content}
                    }
                    hide {
                        ::tooltip::tooltip $grip.delete {Hide content}
                    }
                }
            }
        }
    }
    method HeaderDestroyed {grip} {
        # Releases tooltip registrations and header bookkeeping during destruction.
        #  grip - Destroyed header pathname.
        #
        # Returns: Nothing.
        if {$EditEntry eq "$grip.titleEditor"} {
            my FinishTitleEdit 0
        }
        my CancelDock
        my ClearHeaderTips $grip
        dict unset GripLayout $grip
        dict unset DirtyHeaders $grip
        if {[dict exists $Headers $grip]} {
            dict unset Headers $grip
        }
    }
    method RemovePanel {id} {
        # Removes the docked leaf wrapper and its panel record.
        #  id - Node identifier.
        if {[dict exists $Panels $id]} {
            destroy [dict get $Panels $id pane]
            dict unset Panels $id
        }
    }
    method SyncLeafPanel {id} {
        # Create or update the wrapper and grip for one docked leaf.
        # A redocked content frame no longer supplies its own floating border.
        set frame [my frame $id]
        set leaf [my LeafSettings $frame]
        $frame configure -borderwidth 0 -relief flat
        set enabled [dict get $leaf -focusoutline]
        my WatchLeafFocus $frame $leaf
        if {!$Handles && ![dict get $leaf -border] && !$enabled} {
            my RemovePanel $id
            return
        }
        if {![dict exists $Panels $id]} {
            set pane [::frame $W.pane[incr Serial] -borderwidth 0 -highlightthickness 0]
            dict set Panels $id [dict create pane $pane grip {}]
            bind $pane <Map> [namespace code [list my PanelMapped $id]]
            bind $pane <Configure> [namespace code {
                if {![my TabDragging]} {
                    my CancelDock
                }
            }]
        }
        set pane [dict get $Panels $id pane]
        $pane configure -background [my HullBackground] -highlightthickness 0
        my ApplyLeafBorder $pane $leaf
        set grip [dict get $Panels $id grip]
        if {$Handles} {
            if {$grip eq {}} {
                set grip [my MakeGrip $pane.grip $id]
                dict set Panels $id grip $grip
            }
            my DrawGrip $grip
        } elseif {$grip ne {}} {
            destroy $grip
            dict set Panels $id grip {}
        }
    }
    method ContentMapped {path} {
        # Reapplies pane proportions when a content frame maps after handles are toggled or content is moved.
        #  path - Manager-owned application content frame pathname.
        #
        # Resolve the current node because frame ownership can change during a split or swap.
        # Returns: Nothing.
        set id [my node $path]
        if {$id ne {}} {
            my PanelMapped $id
        }
    }
    method PanelMapped {id} {
        # Reapplies proportions after a wrapper first becomes a native pane.
        #  id - Leaf identifier associated with the wrapper.
        #
        # Tk may settle new pane requests after the initial rebuild callback. Queue placement after mapping.
        # Returns: Nothing.
        if {![dict exists $Nodes $id] || ([my type $id] ne {leaf})} {
            return
        }
        set parent [my parent $id]
        if {$parent ne {}} {
            my Schedule $parent
        }
    }
    method HeaderSeparator {grip background outlined settings atBottom} {
        # Displays a flat color strip or the content-facing edge of a native relief.
        #  grip - Existing header canvas.
        #  background - Theme background used to derive native relief colors.
        #  outlined - Whether the leaf supplies the outer border.
        #  settings - Effective header width, relief and optional flat separator color.
        #  atBottom - True to expose the top edge of a bottom header.
        #
        # A clipping frame exposes one horizontal edge of a larger classic frame.
        # Both pieces forward pointer gestures to the header. No application geometry is changed.
        # Returns: Nothing.
        set clip $grip.separator
        set width [dict get $settings -borderwidth]
        set relief [dict get $settings -relief]
        set color [dict get $settings -separatorcolor]
        set visible [expr {$relief eq "flat" ? ($color ne {}) : $outlined}]
        if {!$width || !$visible} {
            if {[winfo exists $clip]} {
                place forget $clip
            }
            return
        }
        if {![winfo exists $clip]} {
            ::frame $clip -borderwidth 0 -highlightthickness 0 -takefocus 0 -cursor {}
            ::frame $clip.edge -highlightthickness 0 -takefocus 0 -cursor {}
            foreach path [list $clip $clip.edge] {
                foreach event {<ButtonPress-1> <Double-ButtonPress-1> <B1-Motion> <ButtonRelease-1> <<ContextMenu>>} {
                    bind $path $event [bind $grip $event]
                }
            }
        }
        if {$relief eq {flat}} {
            set background $color
        }
        $clip configure -background $background
        $clip.edge configure -background $background -borderwidth $width -relief $relief
        place $clip -bordermode ignore -rely [expr {!$atBottom}] -anchor [expr {$atBottom ? "nw" : "sw"}]\
                -relwidth 1 -height $width
        place $clip.edge -bordermode ignore -x [expr {-$width}] -y [expr {$atBottom ? 0 : -$width-1}] -relwidth 1\
                -width [expr {2*$width}] -height [expr {2*$width+1}]
        raise $clip
    }
    method DrawGrip {grip} {
        # Draws the rectangular header, configured action images, and aligned optional title using theme colors.
        #  grip - Header canvas pathname owned by this manager.
        #
        # With leaf outlines enabled, only the separator between the header and content is drawn.
        # Buttons stay clear of the separator. Title bounds exclude the buttons; center alignment uses symmetric bounds.
        # Returns: Nothing.
        if {![winfo exists $grip]} {
            return
        }
        set bg [ttk::style lookup SplitlayoutHeader.TLabel -background]
        set fg [ttk::style lookup SplitlayoutHeader.TLabel -foreground]
        set font [ttk::style lookup SplitlayoutHeader.TLabel -font]
        if {$bg eq {}} {
            set bg #d9d9d9
        }
        if {$fg eq {}} {
            set fg #606060
        }
        if {$font eq {}} {
            set font TkDefaultFont
        }
        set id [dict get $Headers $grip]
        set action [expr {[dict exists $Floating $id] ? {dock} : {undock}}]
        set frame [my frame $id]
        if {($EditEntry eq "$grip.titleEditor") && ($EditFrame ne $frame)} {
            # A swap can reuse the same header for different content.
            my FinishTitleEdit 0
        }
        set leaf [my LeafSettings $frame]
        set settings [my HeaderSettings $frame]
        set buttons {}
        set lockAction [expr {[my constraints $id -locked] ? {unlock} : {lock}}]
        foreach button {add lock dock close} name {add lock toggle delete} kind [list add $lockAction $action delete] {
            if {$button ni [dict get $settings -buttons]} {
                if {[winfo exists $grip.$name]} {
                    destroy $grip.$name
                }
                continue
            }
            if {![winfo exists $grip.$name]} {
                ttk::button $grip.$name -style SplitlayoutHeader.Toolbutton -width 0 -padding 1\
                        -takefocus 1 -cursor arrow\
                        -command [namespace code [list my GripAction $id $button]]
            }
            set operation [expr {$kind eq {delete} ? [dict get $settings -closeaction] : $kind}]
            $grip.$name state [expr {[my ActionAllowed $id $operation] ? {!disabled} : {disabled}}]
            set image [my ButtonImage $kind]
            # Use the action image in both states; disabling must not substitute a different symbol.
            set images [list $image disabled $image]
            if {[$grip.$name cget -image] ne $images} {
                $grip.$name configure -image $images
            }
            lappend buttons $name
        }
        lassign [my HeaderMetrics $id $grip] height side
        set edge [expr {[dict get $leaf -border] ? 0 : [dict get $settings -borderwidth]}]
        set position [dict get $settings -position]
        set atBottom [expr {$position eq {bottom}}]
        set border [dict get $settings -borderwidth]
        set top [expr {$atBottom ? $border : $edge}]
        set bottom [expr {$atBottom ? $edge : $border}]
        $grip configure -background $bg -relief [dict get $settings -relief] -borderwidth $edge\
                -height [expr {$height-2*$edge}]
        my HeaderSeparator $grip $bg [dict get $leaf -border] $settings $atBottom
        if {![dict exists $Floating $id]} {
            if {([winfo manager $grip] ne {pack}) || ([dict get [pack info $grip] -side] ne $position)} {
                pack $grip -side $position -fill x
            }
        } elseif {[dict exists $Floating $id reserve]} {
            set anchor [expr {$atBottom ? "sw" : "nw"}]
            if {[$frame cget -labelanchor] ne $anchor} {
                $frame configure -labelanchor $anchor
            }
            set inset [my LeafInset $leaf]
            [dict get $Floating $id reserve] configure -height [expr {$height+$inset}]
            place $grip -bordermode ignore -anchor $anchor -rely $atBottom -y [expr {$atBottom ? -$inset : $inset}]\
                    -height $height -x $inset -relwidth 1 -width [expr {-2*$inset}]
        }
        $grip delete heading
        set buttonsWidth [expr {$side*[llength $buttons]}]
        set offset 0
        foreach name $buttons {
            place configure $grip.$name -bordermode ignore -y $top -height $side -width $side
            if {[dict get $settings -buttonside] eq {right}} {
                place configure $grip.$name -relx 1 -x [expr {-$edge-$buttonsWidth+$offset}]
            } else {
                place configure $grip.$name -relx 0 -x [expr {$edge+$offset}]
            }
            incr offset $side
        }
        if {![dict exists $Floating $id] && (![dict exists $Nodes $id] || ([my type $id] ne {leaf}))} {
            return
        }
        set left [expr {$edge+4+([dict get $settings -buttonside] eq {left} ? $buttonsWidth : 0)}]
        set inset [expr {$edge+4+([dict get $settings -buttonside] eq {right} ? $buttonsWidth : 0)}]
        set text [string map [list \n { } \r { } \t { }] [dict get $settings -title]]
        dict set GripLayout $grip [list $left $inset $top $bottom $side $text\
                                       [dict get $settings -titlealign] $font $fg]
        my ResizeGrip $grip
    }
    method ResizeGrip {grip} {
        # Fits the title and inline editor to the current width. Place tracks the buttons and separator.
        #  grip - Header canvas whose appearance was established by DrawGrip.
        if {![dict exists $GripLayout $grip]} {
            return
        }
        lassign [dict get $GripLayout $grip] left inset top bottom side text align font fg
        set right [expr {[winfo width $grip]-$inset}]
        if {[winfo exists $grip.titleEditor]} {
            place $grip.titleEditor -bordermode ignore -x $left -y $top -height $side\
                    -width [expr {max(1,$right-$left)}]
        }
        if {$text eq {}} {
            return
        }
        switch $align {
            left {
                set x $left
                set anchor w
                set available [expr {$right-$left}]
            }
            right {
                set x $right
                set anchor e
                set available [expr {$right-$left}]
            }
            center {
                set x [expr {[winfo width $grip]/2.0}]
                set anchor center
                set available [expr {2*min($x-$left,$right-$x)}]
            }
        }
        if {$available <= 0} {
            $grip delete heading
            return
        }
        if {[font measure $font $text] > $available} {
            set ellipsis …
            if {[font measure $font $ellipsis] > $available} {
                $grip delete heading
                return
            }
            set low 0
            set high [string length $text]
            while {$low < $high} {
                set mid [expr {($low+$high+1)/2}]
                if {[font measure $font "[string range $text 0 $mid-1]$ellipsis"] <= $available} {
                    set low $mid
                } else {
                    set high [expr {$mid-1}]
                }
            }
            set text "[string range $text 0 $low-1]$ellipsis"
        }
        set y [expr {($top+[winfo height $grip]-$bottom)/2.0}]
        if {[$grip find withtag heading] eq {}} {
            $grip create text $x $y -text $text -font $font -fill $fg -anchor $anchor -tags heading
        } else {
            if {[$grip itemcget heading -text] ne $text} {
                $grip itemconfigure heading -text $text
            }
            if {[$grip coords heading] ne [list [expr {double($x)}] $y]} {
                $grip coords heading $x $y
            }
        }
    }

    ### Drag handling methods
    method TabOrderPress {x y} {
        # Starts tab click or reorder tracking for an enabled label.
        #  x - Pointer screen x coordinate.
        #  y - Pointer screen y coordinate.
        #
        # Returns: Tcl break for a handled press.
        set tab [my TabAt $x $y]
        if {($tab eq {}) || ([$Book tab $tab -state] ne {normal}) || ([grab current $W] ne {})} {
            return
        }
        set close [my OnTabClose $x $y]
        if {$close && ![my TabCloseAllowed $tab]} {
            return -code break
        }
        my CancelDrag
        focus $Book
        grab $Book
        set TabOrder [dict create tab $tab x $x y $y active 0 close $close]
        return -code break
    }
    method TabOrderTarget {x y} {
        # Hit-test the label through Tk so images, padding and vertical tab strips are respected.
        set tab [my TabAt $x $y]
        if {($tab eq {}) || ($tab eq [dict get $TabOrder tab])} {
            return
        }
        set vertical [expr {$TabPosition in {left right}}]
        set px [expr {$x - [winfo rootx $Book]}]
        set py [expr {$y - [winfo rooty $Book]}]
        set index [$Book index $tab]
        lassign [my TabRectAt $index $px $py] xlow ylow width height
        set xhigh [expr {$xlow+$width-1}]
        set yhigh [expr {$ylow+$height-1}]
        if {$vertical} {
            set before [expr {2*$py < $ylow+$yhigh}]
            set rect [list $xlow [expr {$before ? $ylow : $yhigh-1}] [expr {$xhigh-$xlow+1}] 2]
        } else {
            set before [expr {2*$px < $xlow+$xhigh}]
            set rect [list [expr {$before ? $xlow : $xhigh-1}] $ylow 2 [expr {$yhigh-$ylow+1}]]
        }
        return [list $tab [expr {$before ? {-before} : {-after}}] $rect]
    }
    method TabOrderMotion {x y} {
        # Updates the insertion marker once the pointer crosses the drag threshold.
        #  x - Pointer screen x coordinate.
        #  y - Pointer screen y coordinate.
        #
        # Returns: Tcl break while tracking a tab.
        if {$TabOrder eq {}} {return}
        if {[grab current $W] ne $Book} {
            my CancelTabOrder
            return
        }
        if {[dict get $TabOrder close]} {
            return -code break
        }
        if {![dict get $TabOrder active]} {
            if {max(abs($x-[dict get $TabOrder x]),abs($y-[dict get $TabOrder y])) <\
                        [dict get $Settings dockopts -threshold]} {
                return -code break
            }
            dict set TabOrder cursor [$Book cget -cursor]
            ::splitlayout::cursors::Apply [info object namespace [self]] $Book drag
            dict set TabOrder active 1
        }
        set marker $Book.orderMarker
        set target [my TabOrderTarget $x $y]
        if {$target ne {}} {
            if {![winfo exists $marker]} {
                my CreatePreview frame $marker dockopts -cursor [$Book cget -cursor]
                bindtags $marker [linsert [bindtags $marker] 0 ${Tag}TabDrag]
            }
            lassign [lindex $target 2] px py width height
            place $marker -x $px -y $py -width $width -height $height
            raise $marker
        } elseif {[winfo exists $marker]} {
            place forget $marker
        }
        return -code break
    }
    method TabOrderRelease {x y} {
        # Commits the selected tab action and releases the grab.
        #  x - Pointer screen x coordinate.
        #  y - Pointer screen y coordinate.
        #
        # Returns: Tcl break for a tracked release.
        if {$TabOrder eq {}} {return}
        set tab [dict get $TabOrder tab]
        set active [dict get $TabOrder active]
        set target {}
        if {$active && ([grab current $W] eq $Book)} {
            set target [my TabOrderTarget $x $y]
        }
        set click [expr {!$active && ([grab current $W] eq $Book) && ([my TabAt $x $y] eq $tab)}]
        set close [dict get $TabOrder close]
        my CancelTabOrder
        if {$close} {
            if {$click && [my OnTabClose $x $y] && [my TabCloseAllowed $tab]} {
                my deletetab $tab
            }
        } elseif {$target ne {}} {
            lassign $target other side
            my movetab $tab $side $other
        } elseif {$click} {
            $Book select $tab
        }
        return -code break
    }
    method CancelTabOrder {} {
        # Cancels tab tracking and restores the grab, cursor and insertion marker.
        if {![info exists TabOrder] || ($TabOrder eq {})} {
            return
        }
        if {[dict get $TabOrder active] && [winfo exists $Book]} {
            $Book configure -cursor [dict get $TabOrder cursor]
        }
        set TabOrder {}
        if {[winfo exists $Book]} {
            if {[grab current $W] eq $Book} {
                grab release $Book
            }
            destroy $Book.orderMarker
        }
    }
    method TabDragging {} {
        # The notebook stays mapped when its source grip changes page.
        return [dict exists $Dock origin]
    }
    method TabFocusOut {path} {
        # Cancels a pane drag when its notebook loses focus.
        #  path - Widget receiving the focus event.
        if {[my TabDragging] && ($path eq $Book) && ([focus -displayof $Book] ne $Book)} {
            my CancelDock
        }
    }
    method TabAt {x y} {
        # Resolve a tab label using theme-aware notebook coordinates.
        if {$Book eq {}} {
            return
        }
        if {[my UsesTabViewport]} {
            # The native notebook extends behind the fixed controls and past the hull.
            # Limit drop/hover hit testing to the part of the label strip the user can see.
            lassign [my DockBounds $W.tabViewport] vx vy vw vh
            if {($x < $vx) || ($y < $vy) || ($x >= $vx+$vw) || ($y >= $vy+$vh)} {
                return
            }
            foreach button [list $W.tabAdd $Book.scrollleft $Book.scrollright] {
                if {![winfo exists $button] || ![winfo ismapped $button]} {
                    continue
                }
                lassign [my DockBounds $button] bx by bw bh
                if {($x >= $bx) && ($x < $bx+$bw) && ($y >= $by) && ($y < $by+$bh)} {
                    return
                }
            }
        }
        set px [expr {$x-[winfo rootx $Book]}]
        set py [expr {$y-[winfo rooty $Book]}]
        if {![catch {$Book index @$px,$py} index] && ($index ne {})} {
            return [lindex [$Book tabs] $index]
        }
        return
    }
    method HoverTab {page} {
        # Schedules selection of a page under the pane drag pointer.
        #  page - Notebook page under the pointer.
        if {$page eq [dict get $Dock hover]} {
            return
        }
        after cancel [dict get $Dock timer]
        dict set Dock timer {}
        dict set Dock hover $page
        if {($page ne {}) && ($page ne [my ActivePage])} {
            dict set Dock timer [after 350 [namespace code [list my OpenHoverTab $page]]]
        }
    }
    method OpenHoverTab {page} {
        # Selects the hovered page if the same drag is still active.
        #  page - Notebook page under the pointer.
        if {![my TabDragging] || ([dict get $Dock hover] ne $page)} {
            return
        }
        dict set Dock timer {}
        $Book select $page
    }
    method DockFocusOut {grip} {
        # Cancels only a drag whose own header has actually lost focus.
        #  grip - Header receiving the FocusOut notification.
        #
        # Starting a drag on another header queues FocusOut for the previous header (including focus within its
        # buttons). That notification must not cancel the new gesture. Ignore stale events if focus has returned.
        # Returns: Nothing. Genuine focus loss from the active drag header still releases its grab and preview.
        if {($Dock ne {}) && ([dict get $Dock receiver] eq $grip) && ([focus -displayof $grip] ne $grip)} {
            my CancelDock
        }
    }
    method HeaderDoublePress {id x y} {
        # Edits the heading or preserves ordinary drag handling when editing is disabled.
        #  id - Docked leaf or floating token.
        #  x - Pointer screen x coordinate.
        #  y - Pointer screen y coordinate.
        if {!$PaneRename || ([grab current $W] ne {})} {
            tailcall my DockPress $id $x $y
        }
        my editpane $id
        return -code break
    }
    method DockPress {id x y} {
        # Arms a leaf drag and captures pointer events with a local grab.
        #  id - Leaf whose grip was pressed.
        #  x - Pointer screen x coordinate.
        #  y - Pointer screen y coordinate.
        #
        # Existing grabs are not replaced. Focus is temporarily assigned to the grip for Escape handling.
        # Returns: Tcl break completion for an accepted press; nothing otherwise.
        my SyncOwner
        if {!$Handles || (![dict exists $Panels $id] && ![dict exists $Floating $id grip]) ||\
                    ([grab current $W] ne {})} {
            return
        }
        my CancelDrag
        set grip [my HeaderGrip $id]
        set PanePress [list $id header $grip $x $y]
        if {![my HandleDragAllowed $id]} {return}
        set floating [expr {[dict exists $Floating $id] || [dict exists $Hidden $id]}]
        my ClearHeaderTips $grip
        set previous [focus]
        set state [dict create source $id grip $grip start [list $x $y] active 0 focus $previous target {} overlays {}\
                           geometry [my DockBounds $W]]
        if {$floating} {
            set frame [my FloatingFrame $id]
            set geometry [wm geometry $frame]
            dict set state floatingGeometry $geometry
            dict set state floatingPosition [my FloatingPosition $frame $geometry]
        }
        # Finish preparing state before taking the grab, so a setup error cannot leave a partial gesture.
        set receiver $grip
        if {$Book ne {}} {
            set receiver $Book
            dict set state receiverCursor [$receiver cget -cursor]
            dict set state origin [my ActivePage]
            dict set state hover {}
            dict set state timer {}
        }
        dict set state receiver $receiver
        grab $receiver
        set Dock $state
        my SyncHandleCursor $grip $id
        focus $receiver
        return -code break
    }
    method DockBounds {path} {
        # Returns a widget's screen rectangle.
        #  path - Existing widget pathname.
        #
        # Returns: Screen x, screen y, width, and height.
        return [list [winfo rootx $path] [winfo rooty $path] [winfo width $path] [winfo height $path]]
    }
    method DockGeometry {} {
        # Cancels docking if the hull moves, resizes, or becomes hidden.
        #
        # Returns: Nothing.
        my SyncOwner
        if {($Dock ne {}) && (![winfo ismapped $W] || ([my DockBounds $W] ne [dict get $Dock geometry]))} {
            my CancelDock
        }
    }
    method NearestEdge {rx ry width height ex ey} {
        # Finds the nearest edge that contains the pointer within its hit band.
        #  rx - Pointer x relative to the target.
        #  ry - Pointer y relative to the target.
        #  width - Target width.
        #  height - Target height.
        #  ex - Width of each vertical edge band.
        #  ey - Height of each horizontal edge band.
        # Returns: Edge name, or empty for the center.
        set side {}
        set nearest 1.0
        foreach candidate {left right top bottom}\
                distance [list [expr {double($rx)/$ex}] [expr {double($width-1-$rx)/$ex}] [expr {double($ry)/$ey}]\
                                  [expr {double($height-1-$ry)/$ey}]] {
            if {$distance < $nearest} {
                set side $candidate
                set nearest $distance
            }
        }
        return $side
    }
    method EdgeRect {side px py width height ex ey} {
        # Computes the screen rectangle of a selected edge band.
        #  side - Selected edge.
        #  px - Target screen x.
        #  py - Target screen y.
        #  width - Target width.
        #  height - Target height.
        #  ex - Width of each vertical edge band.
        #  ey - Height of each horizontal edge band.
        # Returns: Screen x, y, width and height.
        switch $side {
            left {
                return [list $px $py $ex $height]
            }
            right {
                return [list [expr {$px+$width-$ex}] $py $ex $height]
            }
            top {
                return [list $px $py $width $ey]
            }
            bottom {
                return [list $px [expr {$py+$height-$ey}] $width $ey]
            }
        }
    }
    method DockOuterTarget {x y} {
        # Resolves the hull's outer rim to placement outside the entire layout region.
        #  x - Pointer screen x coordinate.
        #  y - Pointer screen y coordinate.
        #
        # Reuse a matching root split by inserting before its first or after its last child. Otherwise an edge move
        # wraps the root. The configurable outer rim is limited to one eighth of the hull size; outside points are
        # handled by DockTarget.
        # Returns: A move destination dictionary, or empty if no outer destination applies.
        set page [my ActivePage]
        set root [dict get $Roots $page]
        if {[my type $root] ne {split}} {
            return
        }
        if {[dict get $Settings dockopts -outerwidth] == 0} {
            return
        }
        lassign [my DockBounds $page] px py width height
        set rx [expr {$x-$px}]
        set ry [expr {$y-$py}]
        if {($rx<0) || ($ry<0) || ($rx>=$width) || ($ry>=$height)} {
            return
        }
        set ex [expr {max(1,min([dict get $Settings dockopts -outerwidth],$width/8))}]
        set ey [expr {max(1,min([dict get $Settings dockopts -outerwidth],$height/8))}]
        set side [my NearestEdge $rx $ry $width $height $ex $ey]
        if {$side eq {}} {
            return
        }
        set orient [expr {$side in {left right} ? {horizontal} : {vertical}}]
        set before [expr {$side in {left top}}]
        set target $root
        set action $side
        if {[dict get $Nodes $root orient] eq $orient} {
            set target [lindex [my children $root] [expr {$before ? 0 : [llength [my children $root]]-1}]]
            set action [expr {$before ? {before} : {after}}]
        }
        set rect [my EdgeRect $side $px $py $width $height $ex $ey]
        return [dict create op move target $target side $action kind outer rect $rect]
    }
    method DockTarget {x y} {
        # Filters geometric drop candidates through the same atomic command validator.
        #  x - Screen x coordinate.
        #  y - Screen y coordinate.
        # Returns: An allowed destination dictionary, or empty for a prohibited drop.
        set target [my RawDockTarget $x $y]
        if {$target eq {}} {
            return
        }
        set source [dict get $Dock source]
        set op [dict get $target op]
        set args [list $source]
        if {($op ne {undock}) && [dict exists $Floating $source]} {
            set op dock
            set opts {}
            if {[dict get $target side] ne {}} {
                dict set opts [dict get $target side] [dict get $target target]
            }
            if {![dict size $opts]} {
                dict set opts placeholder [dict get $target target]
            }
            lappend args {*}[my DockDestination $source $opts]
        } elseif {$op eq {swap}} {
            lappend args [dict get $target target]
        } elseif {$op eq {move}} {
            lappend args [dict get $target side] [dict get $target target]
        }
        if {[catch {my ValidateOperation $op {*}$args} message options]} {
            if {[lrange [dict get $options -errorcode] 0 1] eq {SPLITLAYOUT CONSTRAINT}} {
                return
            }
            return -options $options $message
        }
        return $target
    }
    method RawDockTarget {x y} {
        # Resolves a screen coordinate to a docking operation in this manager only.
        #  x - Screen x coordinate.
        #  y - Screen y coordinate.
        #
        # The outer hull rim takes precedence, followed by native sashes and then leaf edge zones. Geometry hit testing
        # ignores the manager's preview frames; an unrelated widget covering the layout excludes the point.
        # Returns: A dictionary with operation, target, side, kind, and rectangle, or empty for no destination.
        lassign [my DockBounds $W] hx hy hw hh
        set source [dict get $Dock source]
        set floating [dict exists $Floating $source]
        if {($x<$hx) || ($y<$hy) || ($x>=$hx+$hw) || ($y>=$hy+$hh)} {
            if {!$floating && ($x >= [winfo vrootx $W]) && ($y >= [winfo vrooty $W]) &&\
                        ($x < [winfo vrootx $W]+[winfo vrootwidth $W]) &&\
                        ($y < [winfo vrooty $W]+[winfo vrootheight $W])} {
                set frame [my frame $source]
                return [dict create op undock kind undock rect [list $x $y [winfo width $frame] [winfo height $frame]]]
            }
            return
        }
        if {[my TabAt $x $y] ne {}} {return}
        set hit [winfo containing -displayof $W $x $y]
        if {$hit eq "$W.tabAdd"} {
            return
        }
        # The floating source may cover its destination while following the pointer.
        if {$floating && ($hit ne {}) && ([winfo toplevel $hit] eq [my FloatingFrame $source])} {
            set hit $W
        }
        while {($hit ne {}) && ($hit ne $W)} {
            set hit [winfo parent $hit]
        }
        if {$hit ne $W} {
            return
        }
        set page [my ActivePage]
        if {[dict get $Roots $page] eq {}} {
            set rect [my DockBounds $page]
            lassign $rect px py width height
            if {[winfo ismapped $page] && ($x >= $px) && ($y >= $py) && ($x < $px+$width) && ($y < $py+$height)} {
                return [dict create op move side tab target $page kind center rect $rect]
            }
            return
        }
        set outer [my DockOuterTarget $x $y]
        if {$outer ne {}} {
            if {[dict get $outer target] eq [dict get $Dock source]} {
                return
            }
            return $outer
        }
        dict for {id data} $Nodes {
            if {[dict get $data type] ne {split}} {
                continue
            }
            set pw [my panedwindow $id]
            if {![winfo ismapped $pw]} {
                continue
            }
            lassign [my DockBounds $pw] px py width height
            set rx [expr {$x-$px}]
            set ry [expr {$y-$py}]
            if {($rx < 0) || ($ry < 0) || ($rx >= $width) || ($ry >= $height)} {
                continue
            }
            set sash [$pw identify $rx $ry]
            if {$sash eq {}} {
                continue
            }
            set target [lindex [my children $id] [expr {$sash+1}]]
            set pos [$pw sashpos $sash]
            if {[dict get $data orient] eq {horizontal}} {
                set rect [list [expr {$px+$pos}] $py [expr {min([dict get $Settings dockopts -linewidth],$width-$pos)}]\
                                  $height]
            } else {
                set rect [list $px [expr {$py+$pos}] $width\
                                  [expr {min([dict get $Settings dockopts -linewidth],$height-$pos)}]]
            }
            return [dict create op move target $target side before kind sash rect $rect]
        }
        foreach id [my leaves] {
            set pane [my widget $id]
            if {![winfo ismapped $pane]} {
                continue
            }
            lassign [my DockBounds $pane] px py width height
            set rx [expr {$x-$px}]
            set ry [expr {$y-$py}]
            if {($rx < 0) || ($ry < 0) || ($rx >= $width) || ($ry >= $height)} {
                continue
            }
            if {$id eq [dict get $Dock source]} {
                return
            }
            set ex [expr {max(1,min([dict get $Settings dockopts -edgewidth],$width/4))}]
            set ey [expr {max(1,min([dict get $Settings dockopts -edgewidth],$height/4))}]
            set side {}
            if {[dict get $Settings dockopts -edgewidth] > 0} {
                set side [my NearestEdge $rx $ry $width $height $ex $ey]
            }
            set rect [list $px $py $width $height]
            if {($side eq {}) && $floating} {
                if {[my UnusedVacancy $id] && [my NodePage $id] eq [my ActivePage]} {
                    return [dict create op dock target $id side {} kind center rect $rect]
                }
                set side right
            }
            if {$side eq {}} {
                return [dict create op swap target $id side {} kind center rect $rect]
            }
            set rect [my EdgeRect $side $px $py $width $height $ex $ey]
            return [dict create op move target $id side $side kind edge rect $rect]
        }
        return
    }
    method DockMotion {x y} {
        # Updates drag activation, destination, and the lightweight placement preview.
        #  x - Pointer screen x coordinate.
        #  y - Pointer screen y coordinate.
        #
        # The dockopts threshold distinguishes clicks from drags. No layout changes happen here.
        # Returns: Tcl break completion during a gesture; nothing otherwise.
        my TrackPanePress $x $y
        if {$Dock eq {}} {
            return
        }
        if {[grab current $W] ne [dict get $Dock receiver]} {
            my CancelDock
            return
        }
        if {![dict get $Dock active]} {
            lassign [dict get $Dock start] sx sy
            if {max(abs($x-$sx),abs($y-$sy)) < [dict get $Settings dockopts -threshold]} {
                return -code break
            }
            dict set Dock active 1
            my SyncHandleCursor [dict get $Dock grip] [dict get $Dock source]
        }
        set source [dict get $Dock source]
        if {[dict exists $Floating $source]} {
            lassign [dict get $Dock floatingPosition] fx fy
            lassign [dict get $Dock start] sx sy
            wm geometry [my FloatingFrame $source] [format +%d+%d [expr {$fx+$x-$sx}] [expr {$fy+$y-$sy}]]
        }
        if {[my TabDragging]} {
            my HoverTab [my TabAt $x $y]
        }
        set target [my DockTarget $x $y]
        if {$target ne [dict get $Dock target]} {
            dict set Dock target $target
            my DockPreview
        }
        return -code break
    }
    method DockPreview {} {
        # Draws an outline for a swap, an edge band for an edge move, or an insertion line for a sash.
        #
        # Docked moves use hull-child frames. Floating gestures and outside drops use override-redirect
        # windows so the preview remains visible outside the hull and above the floating source.
        # Returns: Nothing.
        set target [dict get $Dock target]
        set external [expr {($target ne {}) && (([dict get $target op] eq {undock}) ||\
                                                      [dict exists $Floating [dict get $Dock source]])}]
        set overlays [dict get $Dock overlays]
        if {($overlays ne {}) && ([winfo toplevel [lindex $overlays 0]] eq [lindex $overlays 0]) != $external} {
            foreach path $overlays {
                destroy $path
            }
            set overlays {}
        }
        if {$overlays eq {}} {
            for {set i 0} {$i < 4} {incr i} {
                set path $W.drop[incr Serial]
                if {$external} {
                    my CreatePreview toplevel $path dockopts -borderwidth 0
                    wm overrideredirect $path 1
                    wm withdraw $path
                } else {
                    my CreatePreview frame $path dockopts -borderwidth 0
                }
                lappend overlays $path
            }
            dict set Dock overlays $overlays
        }
        foreach path $overlays {
            if {!$external} {
                place forget $path
            }
        }
        my HighlightSplit $target
        if {$target eq {}} {
            return
        }
        lassign [dict get $target rect] x y width height
        if {!$external} {
            set x [expr {$x-[winfo rootx $W]}]
            set y [expr {$y-[winfo rooty $W]}]
        }
        if {([dict get $target op] eq {undock}) || ([dict get $target kind] eq {center})} {
            set t [expr {min([dict get $Settings dockopts -linewidth],$width,$height)}]
            set boxes [list [list $x $y $width $t] [list $x [expr {$y+$height-$t}] $width $t] [list $x $y $t $height]\
                               [list [expr {$x+$width-$t}] $y $t $height]]
        } else {
            set boxes [list [list $x $y $width $height]]
        }
        foreach path $overlays box $boxes {
            if {$box eq {}} {
                if {$external} {
                    wm withdraw $path
                }
                continue
            }
            lassign $box x y width height
            if {$external} {
                wm geometry $path [format %dx%d%+d%+d $width $height $x $y]
                wm deiconify $path
            } else {
                place $path -x $x -y $y -width $width -height $height
            }
            raise $path
        }
    }
    method DockRelease {x y} {
        # Commits a swap, move, dock, or undock after releasing gesture resources.
        #  x - Release screen x coordinate.
        #  y - Release screen y coordinate.
        #
        # A click on the original grip reports a primary pane click. Floating releases without a docking destination
        # retain the new position.
        # Returns: Tcl break completion during a gesture; nothing otherwise.
        set press [my TakePanePress $x $y]
        if {$Dock eq {}} {
            if {($press ne {}) && ([lindex $press 1] eq {header})} {
                my PaneClick [lindex $press 0] header primary 1 $x $y
            }
            return
        }
        set source [dict get $Dock source]
        set target {}
        if {([grab current $W] ne [dict get $Dock receiver]) || [dict get $Dock active]} {
            set press {}}
        if {[dict get $Dock active] && ([grab current $W] eq [dict get $Dock receiver])} {
            set target [my DockTarget $x $y]
        }
        # A released floating window retains its new position; Escape restores it.
        if {[dict exists $Dock floatingGeometry]} {
            dict unset Dock floatingGeometry
        }
        my CancelDock
        if {$press ne {}} {
            my PaneClick $source header primary 1 $x $y
        } elseif {$target ne {}} {
            if {[dict get $target op] eq {undock}} {
                my undock $source -geometry [format %dx%d%+d%+d [winfo width [my frame $source]]\
                                                     [winfo height [my frame $source]] $x $y]
            } elseif {[dict exists $Floating $source]} {
                if {[dict get $target side] eq {}} {
                    my RestoreContent $source [dict create placeholder [dict get $target target]]\
                            [dict get $Floating $source placement] 1
                } else {
                    my dock $source -[dict get $target side] [dict get $target target]
                }
            } elseif {[dict get $target op] eq {swap}} {
                my swap $source [dict get $target target]
            } else {
                my move $source -[dict get $target side] [dict get $target target]
            }
        }
        return -code break
    }
    method DockEscape {} {
        # Cancels an armed or active content drag without changing the layout.
        #
        # Returns: Tcl break completion when cancelled; nothing otherwise.
        set PanePress {}
        if {$Dock eq {}} {
            return
        }
        if {[my TabDragging]} {
            $Book select [dict get $Dock origin]
        }
        my CancelDock
        return -code break
    }
    method CancelDock {} {
        # Removes a docking preview and releases only the grab and focus owned by this gesture.
        #
        # Safe during partial construction, widget destruction, and repeated cleanup. No drop is committed.
        # Returns: Nothing.
        set PanePress {}
        if {![info exists Dock] || ($Dock eq {})} {
            return
        }
        my HighlightSplit {}
        set state $Dock
        set Dock {}
        set source [dict get $state source]
        if {[dict exists $state floatingGeometry] && [dict exists $Floating $source]} {
            wm geometry [my FloatingFrame $source] [dict get $state floatingGeometry]
        }
        if {[dict exists $state timer]} {
            after cancel [dict get $state timer]
        }
        set receiver [dict get $state receiver]
        if {[dict exists $state receiverCursor] && [winfo exists $receiver]} {
            $receiver configure -cursor [dict get $state receiverCursor]
        }
        if {[winfo exists $receiver] && ([grab current $receiver] eq $receiver)} {
            grab release $receiver
        }
        foreach path [dict get $state overlays] {
            if {[winfo exists $path]} {
                destroy $path
            }
        }
        set previous [dict get $state focus]
        if {!$Closing && ([focus] eq $receiver) && ($previous ne {}) && [winfo exists $previous]} {
            focus $previous
        }
        if {!$Closing} {
            my SyncHeaderTips
        }
    }

    ### Sash resizing methods
    # Manager-controlled gestures run before TPanedwindow bindings. Deferred previews coalesce at idle.
    # Throttled live gestures use one timer per drag and sample the latest motion without a nested event loop.
    method DeferredPress {pw rootX rootY x y} {
        # Starts a deferred, throttled or constrained sash gesture.
        #  pw - Panedwindow receiving the button press.
        #  rootX - Pointer x coordinate in screen coordinates.
        #  rootY - Pointer y coordinate in screen coordinates.
        #  x - Pointer x coordinate relative to the panedwindow.
        #  y - Pointer y coordinate relative to the panedwindow.
        #
        # Runs before native class bindings. Non-sash presses and unrestricted native drags pass through. An
        # accepted gesture applies any pending proportions, records the initial sash and focus state, and creates the
        # configured preview surface without resizing content.
        #
        # Returns: Nothing for a pass-through event; Tcl break completion for an accepted gesture.
        my SyncOwner
        set sash [$pw identify sash $x $y]
        if {$sash eq {}} {
            return
        }
        set id [my node $pw]
        if {$id eq {}} {
            return
        }
        if {[my SashLocked $id $sash]} {
            my CancelDrag
            set LivePress [dict create pw $pw cancelled 1]
            return -code break
        }
        if {$Opaque && !$ResizeInterval && ![dict size $Minimums] && ![my HasResizeLocks]} {
            my CancelDrag
            set LivePress [dict create pw $pw cancelled 0 sash $sash position [$pw sashpos $sash]]
            return
        }
        my CancelDrag
        set LivePress {}
        if {[dict exists $Pending $id]} {
            after cancel [dict get $Pending $id]
            my ApplyRatio $id
        }
        set orient [$pw cget -orient]
        set coordinate [expr {$orient eq {horizontal} ? $rootX : $rootY}]
        set proxy {}
        if {!$Opaque && ($Preview ne {none})} {
            set proxy $W.proxy[incr Serial]
            if {$Preview eq {window}} {
                my CreatePreview toplevel $proxy sashpreviewopts -borderwidth 0
                wm withdraw $proxy
                wm overrideredirect $proxy 1
                wm transient $proxy $Owner
                wm resizable $proxy 0 0
            } else {
                my CreatePreview frame $proxy sashpreviewopts -borderwidth 1 -relief raised
            }
        }
        set Drag [dict create pw $pw id $id sash $sash orient $orient start $coordinate position [$pw sashpos $sash]\
                          target [$pw sashpos $sash] proxy $proxy focus [focus] previewAfter {} shownGeometry {}\
                          resizeAfter {} motion {}\
                          rootPosition [list [winfo rootx $pw] [winfo rooty $pw]]]
        focus $pw
        my ShowProxy
        return -code break
    }
    method DeferredMotion {pw rootX rootY} {
        # Handles pointer motion for an active manager-controlled sash gesture.
        #  pw - Panedwindow receiving the motion event.
        #  rootX - Pointer x coordinate in screen coordinates.
        #  rootY - Pointer y coordinate in screen coordinates.
        #
        # During a throttle interval retain only the latest pointer coordinates for the next update.
        #
        # Returns: Nothing for an unrelated event; Tcl break completion for handled motion.
        if {($LivePress ne {}) && [dict get $LivePress pw] eq $pw && [dict get $LivePress cancelled]} {
            return -code break
        }
        if {($Drag eq {}) || ([dict get $Drag pw] ne $pw)} {
            return
        }
        if {!$Opaque} {
            my MoveProxy $rootX $rootY
        } elseif {[dict get $Drag resizeAfter] ne {}} {
            dict set Drag motion [list $rootX $rootY]
        } else {
            my ApplyLiveMotion $rootX $rootY
        }
        return -code break
    }
    method ApplyLiveMotion {rootX rootY} {
        # Applies a live sash position using the current bounds and starts the next throttle interval.
        #  rootX - Pointer x coordinate in screen coordinates.
        #  rootY - Pointer y coordinate in screen coordinates.
        my MoveProxy $rootX $rootY 0
        set pw [dict get $Drag pw]
        $pw sashpos [dict get $Drag sash] [dict get $Drag target]
        my SashMoved $pw
        if {$ResizeInterval} {
            dict set Drag resizeAfter [after $ResizeInterval [namespace code {my FlushLiveMotion}]]
        }
    }
    method FlushLiveMotion {} {
        # Applies the latest queued motion. Leave the timer stopped when the pointer has been stationary.
        dict set Drag resizeAfter {}
        set motion [dict get $Drag motion]
        if {$motion ne {}} {
            dict set Drag motion {}
            my ApplyLiveMotion {*}$motion
        }
    }
    method MoveProxy {rootX rootY {show 1}} {
        # Updates the target position for a manager-controlled sash gesture.
        #  rootX - Current pointer x coordinate in screen coordinates.
        #  rootY - Current pointer y coordinate in screen coordinates.
        #  show - Whether to schedule a preview refresh; defaults to 1.
        #
        # Computes movement relative to the initial pointer position, constrains the target between neighboring sashes
        # and the split bounds, and coalesces preview updates at idle. A false show value samples the release position
        # without scheduling another preview refresh. Requires an active gesture.
        #
        # Returns: Nothing.
        set pw [dict get $Drag pw]
        set sash [dict get $Drag sash]
        set coordinate [expr {[dict get $Drag orient] eq {horizontal} ? $rootX : $rootY}]
        set target [expr {[dict get $Drag position]+$coordinate-[dict get $Drag start]}]
        set lower 0
        set upper [my Extent [dict get $Drag id]]
        if {$sash > 0} {
            set lower [$pw sashpos [expr {$sash-1}]]
        }
        if {$sash < [llength [$pw panes]]-2} {
            set upper [$pw sashpos [expr {$sash+1}]]
        }
        if {[my HasResizeLocks]} {
            set gap [my SashThickness [dict get $Drag id]]
            if {$sash > 0} {
                incr lower $gap
            }
            incr upper -$gap
        }
        set target [expr {max($lower,min($upper,$target))}]
        dict set Drag target [my ConstrainSash [dict get $Drag id] $sash $target]
        if {$show && ([dict get $Drag proxy] ne {}) && ([dict get $Drag previewAfter] eq {})} {
            dict set Drag previewAfter [after idle [namespace code {my ShowProxy}]]
        }
    }
    method ShowProxy {} {
        # Displays the deferred sash preview at its latest target.
        #
        # Clears the preview idle token. The none mode creates no visual surface. The window mode positions a separate
        # toplevel; inline places a frame relative to the hull. The configurable-width marker is constrained to the
        # split bounds, and unchanged geometry is skipped. Content panes are not resized.
        #
        # Returns: Nothing.
        if {$Drag eq {}} {
            return
        }
        dict set Drag previewAfter {}
        set proxy [dict get $Drag proxy]
        if {$proxy eq {}} {
            return
        }
        set pw [dict get $Drag pw]
        set x [winfo rootx $pw]
        set y [winfo rooty $pw]
        set position [dict get $Drag target]
        set width [winfo width $pw]
        set height [winfo height $pw]
        set thickness [dict get $Settings sashpreviewopts -width]
        if {[dict get $Drag orient] eq {horizontal}} {
            set x [expr {$x+max(0,min($width-$thickness,$position))}]
            set width [expr {min($thickness,$width)}]
        } else {
            set y [expr {$y+max(0,min($height-$thickness,$position))}]
            set height [expr {min($thickness,$height)}]
        }
        set geometry [list $x $y $width $height]
        if {$geometry eq [dict get $Drag shownGeometry]} {
            return
        }
        dict set Drag shownGeometry $geometry
        if {$Preview eq {window}} {
            # Explicit '+' keeps negative root coordinates absolute, including
            # monitors to the left of or above the primary display.
            wm geometry $proxy ${width}x${height}+${x}+${y}
            if {[wm state $proxy] eq {withdrawn}} {
                wm deiconify $proxy
                raise $proxy
            }
        } else {
            place $proxy -x [expr {$x-[winfo rootx $W]}] -y [expr {$y-[winfo rooty $W]}] -width $width -height $height
            raise $proxy
        }
    }
    method DeferredRelease {pw rootX rootY} {
        # Commits the release position without waiting for a preview or live resize timer.
        #  pw - Panedwindow receiving the button release.
        #  rootX - Pointer x coordinate in screen coordinates.
        #  rootY - Pointer y coordinate in screen coordinates.
        #
        # Samples the release position, moves the native sash, and captures the resulting proportions. Cleanup runs even
        # if sash placement fails. Actual layout work is requested before the preview is destroyed.
        #
        # Returns: Nothing for an unrelated event; Tcl break completion for a handled release.
        if {($LivePress ne {}) && ([dict get $LivePress pw] eq $pw)} {
            return
        }
        if {($Drag eq {}) || ([dict get $Drag pw] ne $pw)} {
            return
        }
        # Sample the release coordinate without moving a soon-to-be-deleted
        # preview. Queue layout before preview removal generates exposure work.
        my MoveProxy $rootX $rootY 0
        set sash [dict get $Drag sash]
        set start [dict get $Drag position]
        set target [dict get $Drag target]
        try {
            $pw sashpos $sash $target
            my SashMoved $pw
        } finally {
            my CancelDrag
        }
        my ReportSash $pw $sash $start
        return -code break
    }
    method DeferredEscape {} {
        # Cancels a manager-controlled sash gesture in response to Escape.
        #
        # Discards the deferred target; movement already applied in live mode is retained.
        #
        # Returns: Nothing without an active gesture; Tcl break completion after cancellation.
        if {$Drag eq {}} {
            return
        }
        my CancelDrag
        return -code break
    }
    method CancelDrag {} {
        # Cancels dragging and releases pending callbacks and preview resources.
        #
        # Clears gesture state, cancels preview and resize callbacks, and destroys any preview. Restores the
        # previous focus when it still exists, focus remains on the dragged panedwindow, and teardown is not underway.
        # The target sash position is not committed. Safe without an active gesture.
        #
        # Returns: Nothing.
        my CancelTabOrder
        if {[info exists LivePress] && ($LivePress ne {})} {
            dict set LivePress cancelled 1
        }
        my CancelDock
        if {![info exists Drag] || ($Drag eq {})} {
            return
        }
        set drag $Drag
        set Drag {}
        if {[dict get $drag resizeAfter] ne {}} {
            after cancel [dict get $drag resizeAfter]
        }
        if {[dict get $drag previewAfter] ne {}} {
            after cancel [dict get $drag previewAfter]
        }
        set proxy [dict get $drag proxy]
        if {($proxy ne {}) && [winfo exists $proxy]} {
            destroy $proxy
        }
        set oldFocus [dict get $drag focus]
        if {!$Closing && ([focus] eq [dict get $drag pw]) && ($oldFocus ne {}) && [winfo exists $oldFocus]} {
            focus $oldFocus
        }
    }

    ### Owner window methods
    method SyncOwner {} {
        # Tracks the actual containing toplevel after ancestor docking or promotion.
        #
        # Cancels gestures whose coordinates or preview owner may be stale, removes only this instance's tag from
        # the previous owner, and installs it once on the new owner. Safe before mapping and during teardown.
        # Returns: Nothing.
        if {$Closing || ![info exists W] || ![winfo exists $W]} {
            return
        }
        set current [winfo toplevel $W]
        if {$Owner eq $current} {
            return
        }
        my CancelDrag
        set ownerTag ${Tag}Owner
        if {($Owner ne {}) && [winfo exists $Owner]} {
            bindtags $Owner [lsearch -all -inline -not -exact [bindtags $Owner] $ownerTag]
        }
        set Owner $current
        set tags [lsearch -all -inline -not -exact [bindtags $Owner] $ownerTag]
        bindtags $Owner [linsert $tags 0 $ownerTag]
    }
    method RefreshNestedOwners {frame} {
        # Updates nested splitlayout instances after an ancestor's successful docking transition.
        #  frame - Retained content frame whose containing toplevel has changed.
        #
        # Visits actual descendants, including hidden managers. Independent floating descendants resolve their own
        # unchanged toplevel. Only splitlayout objects receive the private synchronization call; application widgets
        # are neither configured nor sent synthetic events.
        # Returns: Nothing.
        set pending [list $frame]
        while {[llength $pending]} {
            set path [lindex $pending end]
            set pending [lrange $pending 0 end-1]
            if {![winfo exists $path]} {
                continue
            }
            lappend pending {*}[winfo children $path]
            if {[info object isa object ::$path] && [info object isa typeof ::$path ::splitlayout::splitlayout]} {
                namespace eval [info object namespace ::$path] {my SyncOwner}
            }
        }
    }
    method OwnerChanged {path} {
        # Cancels deferred dragging when the owner moves the split.
        #  path - Widget pathname reported by the owner Configure event.
        #
        # For an active gesture on the owner toplevel, compares the current split screen position with the saved
        # position. A change invalidates the drag.
        #
        # Returns: Nothing.
        my SyncOwner
        if {$path eq $Owner} {
            my DockGeometry
        }
        if {($path ne $Owner) || ($Drag eq {})} {
            return
        }
        set pw [dict get $Drag pw]
        if {[list [winfo rootx $pw] [winfo rooty $pw]] ne [dict get $Drag rootPosition]} {
            my CancelDrag
        }
    }
    method OwnerUnmapped {path} {
        # Cancels deferred dragging when the owner is unmapped.
        #  path - Widget pathname reported by the Unmap event.
        #
        # Events whose pathname does not match the owner toplevel are ignored.
        #
        # Returns: Nothing.
        my SyncOwner
        if {$path eq $Owner} {
            my CancelDrag
        }
    }
}

namespace eval splitlayout {
    namespace export splitlayout
}
