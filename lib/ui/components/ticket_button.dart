import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:ticketcher/ticketcher.dart';

/// The festival's ticket-shaped button, driven by a [Command].
///
/// A [CommandBuilder] picks the face for the command's state:
/// - idle / done: [label] (or [dataLabel] of the result, if given)
/// - running: [runningLabel]; taps are ignored, so it can't double-submit
/// - failed: [errorLabel] with an error border; tapping runs it again
///
/// The button only *shows* state. The page still owns the side effects
/// (snackbar on error, navigation on success) via `registerHandler`, and
/// that `errors` listener is required: [CommandBuilder] asserts that a
/// failing command has a local error handler.
///
/// For a plain action with no async work (e.g. navigation), use
/// [TicketButton.tap], which wraps the callback in its own sync command.
class TicketButton<TParam, TResult> extends StatefulWidget {
  const TicketButton({
    super.key,
    required Command<TParam, TResult> this.command,
    required this.label,
    this.param,
    this.paramBuilder,
    this.runningLabel = 'Working...',
    this.errorLabel,
    this.dataLabel,
    this.beforeRun,
  }) : onTap = null;

  /// A button for a plain callback. The callback runs inside a sync command
  /// owned by this button, so it gets the same error face as any other.
  const TicketButton.tap({
    super.key,
    required this.label,
    required VoidCallback this.onTap,
  }) : command = null,
       param = null,
       paramBuilder = null,
       runningLabel = '',
       errorLabel = null,
       dataLabel = null,
       beforeRun = null;

  final Command<TParam, TResult>? command;
  final VoidCallback? onTap;

  /// Passed to `command.run` on tap. Read at tap time, so it can change
  /// between builds (e.g. the current seat selection).
  final TParam? param;

  /// Builds the param when the button is tapped, instead of using [param].
  /// Use it when the param comes from something that changes without a
  /// rebuild, such as text fields.
  final TParam Function()? paramBuilder;

  final String label;
  final String runningLabel;

  /// Shown after a run started by this button fails. Defaults to [label].
  final String? errorLabel;

  /// Builds the label from the command's latest result, for commands that
  /// return data. Without it, [label] is shown whenever the command is idle.
  final String Function(TResult data)? dataLabel;

  /// Called on tap, before the command runs. Return false to skip the run,
  /// e.g. when a form doesn't validate.
  final bool Function()? beforeRun;

  @override
  State<TicketButton<TParam, TResult>> createState() =>
      _TicketButtonState<TParam, TResult>();
}

class _TicketButtonState<TParam, TResult>
    extends State<TicketButton<TParam, TResult>> {
  /// Backs [TicketButton.tap]. Reads `widget.onTap` at call time so a
  /// rebuilt parent's new callback is always the one that runs.
  Command<void, void>? _tapCommand;
  ListenableSubscription? _tapErrors;

  /// Commands are often shared singletons, and a command keeps its last
  /// error until it runs again. Only show the error face for a run this
  /// button started, so revisiting a page doesn't show a stale failure.
  bool _ranHere = false;

  @override
  void initState() {
    super.initState();
    if (widget.command == null) {
      _tapCommand = Command.createSyncNoParamNoResult(() => widget.onTap!());
      // A local listener, so the error is handled here rather than by the
      // global handler, and CommandBuilder's assert is satisfied.
      _tapErrors = _tapCommand!.errors.listen((error, _) {
        if (error != null) debugPrint('TicketButton action failed: $error');
      });
    }
  }

  @override
  void dispose() {
    _tapErrors?.cancel();
    _tapCommand?.dispose();
    super.dispose();
  }

  Command<TParam, TResult> get _command =>
      widget.command ?? _tapCommand! as Command<TParam, TResult>;

  void _run() {
    if (widget.beforeRun?.call() == false) return;
    _ranHere = true;
    _command.run(widget.paramBuilder?.call() ?? widget.param);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dataLabel = widget.dataLabel;
    Widget idle([String? text]) =>
        _TicketFace(label: text ?? widget.label, onTap: _run);

    return CommandBuilder<TParam, TResult>(
      command: _command,
      // onSuccess takes priority over onData, so pass only one of them.
      onSuccess: dataLabel == null ? (context, _) => idle() : null,
      onData: dataLabel == null
          ? null
          : (context, data, _) => idle(dataLabel(data)),
      onNullData: dataLabel == null ? null : (context, _) => idle(),
      whileRunning: (context, _, _) =>
          _TicketFace(label: widget.runningLabel, onTap: null),
      onError: (context, error, _, _) => _ranHere
          ? Column(
              children: [
                _TicketFace(
                  label: widget.errorLabel ?? widget.label,
                  onTap: _run,
                ),
                Text(
                  error.toString().replaceFirst('Exception: ', ''),
                  style: theme.textTheme.bodyLarge?.copyWith(color: Colors.red),
                ),
              ],
            )
          : idle(),
    );
  }
}

/// The ticket artwork. A null [onTap] disables it (used while running).
class _TicketFace extends StatelessWidget {
  const _TicketFace({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      mouseCursor: onTap == null ? SystemMouseCursors.basic : null,
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      child: SizedBox(
        width: 450,
        height: 100,
        child: Ticketcher.horizontal(
          notchRadius: 0.0,
          decoration: TicketcherDecoration(
            backgroundColor: const Color(0xFF1C1F2A),
            border: Border.all(color: Colors.white),
            borderRadius: .zero,
            punchHoles: [
              PunchHole(alignment: Alignment.centerRight, radius: 32),
            ],
            divider: .dashed(thickness: 4, dashWidth: 2, dashSpace: 2),
          ),
          sections: [
            Section(
              widthFactor: 4,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                label,
                style: theme.textTheme.displayLarge?.copyWith(fontSize: 48),
              ),
            ),
            Section(
              widthFactor: 1,
              padding: const EdgeInsets.all(20),
              child: const SizedBox(width: 1),
            ),
          ],
        ),
      ),
    );
  }
}
