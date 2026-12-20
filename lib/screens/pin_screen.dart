import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PinScreen extends StatefulWidget {
  final String? expectedPin;
  final bool isSetup;
  final VoidCallback? onSuccess;

  const PinScreen({
    super.key,
    this.expectedPin,
    this.isSetup = false,
    this.onSuccess,
  });

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _entered = '';
  String? _firstSetupPin;
  String? _error;

  void _onDigit(String digit) {
    if (_entered.length >= 4) return;
    setState(() {
      _error = null;
      _entered += digit;
    });

    if (_entered.length == 4) {
      Future.delayed(const Duration(milliseconds: 120), _validate);
    }
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() {
      _error = null;
      _entered = _entered.substring(0, _entered.length - 1);
    });
  }

  void _validate() {
    if (widget.isSetup) {
      if (_firstSetupPin == null) {
        setState(() {
          _firstSetupPin = _entered;
          _entered = '';
        });
      } else {
        if (_entered == _firstSetupPin) {
          Navigator.pop(context, _entered);
        } else {
          setState(() {
            _error = 'Les codes PIN ne correspondent pas. Réessayez.';
            _firstSetupPin = null;
            _entered = '';
          });
        }
      }
    } else {
      if (_entered == widget.expectedPin) {
        widget.onSuccess?.call();
      } else {
        setState(() {
          _error = 'Code PIN incorrect';
          _entered = '';
        });
      }
    }
  }

  Widget _buildKey(String label, {VoidCallback? onTap, IconData? icon}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 74,
        height: 74,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).cardColor,
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: icon != null
            ? Icon(icon, size: 26, color: AppColors.primary)
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isSetup
        ? (_firstSetupPin == null
            ? 'Créer un code PIN'
            : 'Confirmez le code PIN')
        : 'MediRappel verrouillé';

    final subtitle = widget.isSetup
        ? 'Choisissez un code à 4 chiffres pour protéger vos données'
        : 'Entrez votre code PIN pour accéder à vos traitements';

    return Scaffold(
      appBar: widget.isSetup
          ? AppBar(title: const Text('Sécurité PIN'))
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryLight, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.lock_rounded,
                    color: Colors.white, size: 36),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  final filled = index < _entered.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? AppColors.primary : Colors.transparent,
                      border: Border.all(
                        color: _error != null
                            ? AppColors.danger
                            : AppColors.primary,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 22,
                child: _error != null
                    ? Text(
                        _error!,
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      )
                    : null,
              ),
              const Spacer(),
              for (final row in [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: row
                        .map((d) => _buildKey(d, onTap: () => _onDigit(d)))
                        .toList(),
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const SizedBox(width: 74, height: 74),
                  _buildKey('0', onTap: () => _onDigit('0')),
                  _buildKey('',
                      icon: Icons.backspace_outlined, onTap: _onBackspace),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
