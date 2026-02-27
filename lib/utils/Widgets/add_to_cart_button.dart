import '../../../../../../utils/app_imports/app_imports.dart';

class AddToCartButton extends StatelessWidget {
  final VoidCallback onTap;
  const AddToCartButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white, // Move background color here
      borderRadius: BorderRadius.circular(4),
      elevation: 4, // Replaces boxShadow
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: const Icon(Icons.add, size: 20, color: Colors.black),
        ),
      ),
    );
  }
}
