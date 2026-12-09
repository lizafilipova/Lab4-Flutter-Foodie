import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

const background = Color(0xFFCBD5E6);
const ink = Color(0xFF17191E);
const accent = Color(0xFFF5D88E);

void main() => runApp(const Foodie());

class Recipe {
  final String name, category, emoji, description;
  final int minutes;
  final List<String> ingredients, steps;
  const Recipe(this.name, this.category, this.emoji, this.minutes,
      this.description, this.ingredients, this.steps);
  factory Recipe.fromJson(Map<String, dynamic> j) => Recipe(
    j['name'] as String, j['category'] as String, j['emoji'] as String,
    j['minutes'] as int, j['description'] as String,
    List<String>.from(j['ingredients']), List<String>.from(j['steps']));
}

class Foodie extends StatelessWidget {
  const Foodie({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'Foodie',
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(seedColor: background, primary: ink, secondary: accent),
      fontFamily: 'Roboto'), home: const Home());
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  String category = 'All', query = '';
  bool loading = true;
  String? error;
  List<Recipe> recipes = [];
  final Set<String> saved = {};
  final Set<String> cooked = {};
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    setState(() {loading = true; error = null;});
    try {
      final raw = await rootBundle.loadString('assets/recipes.json');
      final items = (jsonDecode(raw) as List).map((j) => Recipe.fromJson(j as Map<String,dynamic>)).toList();
      if (!mounted) return;
      setState(() {recipes = items; loading = false;});
    } catch (_) {
      if (!mounted) return;
      setState(() {error = 'Could not load recipes.'; loading = false;});
    }
  }
  void toggle(Recipe r) => setState(() { if (!saved.add(r.name)) saved.remove(r.name); });
  void open(Recipe r) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => Details(
    recipe: r, isSaved: () => saved.contains(r.name), isCooked: () => cooked.contains(r.name),
    onSave: () => toggle(r), onCook: () => setState(() {if (!cooked.add(r.name)) cooked.remove(r.name);}))));
  @override
  Widget build(BuildContext context) {
    final filtered = recipes.where((r) => (category == 'All' || r.category == category) && r.name.toLowerCase().contains(query.toLowerCase())).toList();
    final favorites = recipes.where((r) => saved.contains(r.name)).toList();
    return Scaffold(
      bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(16,0,16,10), child: ClipRRect(borderRadius: BorderRadius.circular(28), child: NavigationBar(
        backgroundColor: Colors.white, indicatorColor: accent, selectedIndex: tab, onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'), NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Saved'), NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile')])))),
      body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: Padding(padding: const EdgeInsets.fromLTRB(20,16,20,0), child:
        loading ? const Center(child: CircularProgressIndicator()) : error != null ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(error!), TextButton(onPressed: load, child: const Text('Retry'))])) :
        tab == 2 ? profile() : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tab == 0 ? 'foodie.' : 'Your collection', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -1.5)),
          Text(tab == 0 ? 'Good food. Good mood.' : 'All your favorite recipes.', style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 20),
          if (tab == 0) ...[
            TextField(onChanged: (s) => setState(() => query = s), controller: null, decoration: InputDecoration(hintText: query.isEmpty ? 'Search recipes' : query, prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none))),
            const SizedBox(height: 12),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ['All','Breakfast','Lunch','Dinner','Dessert'].map((c) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(c), selected: category == c, selectedColor: accent, onSelected: (_) => setState(() => category = c)))).toList())),
            const SizedBox(height: 10),
          ],
          Expanded(child: (tab == 0 ? filtered : favorites).isEmpty ? Center(child: Text(tab == 0 ? 'No recipes found.' : 'Tap a heart to save a recipe.')) : ListView.builder(itemCount: (tab == 0 ? filtered : favorites).length, itemBuilder: (_, i) {
            final r = (tab == 0 ? filtered : favorites)[i];
            return RecipeCard(recipe: r, saved: saved.contains(r.name), onSave: () => toggle(r), onOpen: () => open(r));
          })),
        ]))))));
  }
  Widget profile() => ListView(children: [
    const Text('Your profile', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800)), const SizedBox(height: 24),
    Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)), child: Column(children: [
      const CircleAvatar(radius: 35, backgroundColor: accent, child: Icon(Icons.person, size: 36, color: ink)), const SizedBox(height: 12),
      const Text('Hey, foodie!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const Text('Your little cooking journal'), const SizedBox(height: 24),
      ListTile(leading: const Icon(Icons.favorite_outline), title: const Text('Saved recipes'), trailing: Text('${saved.length}')),
      ListTile(leading: const Icon(Icons.check_circle_outline), title: const Text('Cooked recipes'), trailing: Text('${cooked.length}')),
      ListTile(leading: const Icon(Icons.restaurant_menu), title: const Text('Available recipes'), trailing: Text('${recipes.length}')),
    ])), const SizedBox(height: 16), const Center(child: Text('Foodie • Flutter Lab 4'))]);
}

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final bool saved;
  final VoidCallback onSave, onOpen;
  const RecipeCard({super.key, required this.recipe, required this.saved, required this.onSave, required this.onOpen});
  @override
  Widget build(BuildContext context) => Card(color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(recipe.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text('${recipe.category}  •  ${recipe.minutes} min')])), IconButton(tooltip: 'Save recipe', onPressed: onSave, icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: saved ? Colors.redAccent : ink))]),
    const SizedBox(height: 10), InkWell(onTap: onOpen, borderRadius: BorderRadius.circular(18), child: FoodArt(recipe: recipe, height: 150)),
    const SizedBox(height: 8), Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: onOpen, style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: ink), child: const Text('Details  →')))
  ])));
}

class FoodArt extends StatelessWidget {
  final Recipe recipe; final double height;
  const FoodArt({super.key, required this.recipe, required this.height});
  @override
  Widget build(BuildContext context) => Container(height: height, width: double.infinity, decoration: BoxDecoration(color: const Color(0xFFF4EDE2), borderRadius: BorderRadius.circular(18)), child: Center(child: Text(recipe.emoji, style: TextStyle(fontSize: height * .53))));
}

class Details extends StatefulWidget {
  final Recipe recipe;
  final bool Function() isSaved, isCooked;
  final VoidCallback onSave, onCook;
  const Details({super.key, required this.recipe, required this.isSaved, required this.isCooked, required this.onSave, required this.onCook});
  @override
  State<Details> createState() => _DetailsState();
}
class _DetailsState extends State<Details> {
  final Set<int> checked = {};
  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    return Scaffold(appBar: AppBar(backgroundColor: background, title: const Text('Recipe details'), actions: [IconButton(tooltip: 'Save recipe', onPressed: () {widget.onSave(); setState(() {});}, icon: Icon(widget.isSaved() ? Icons.favorite : Icons.favorite_border, color: widget.isSaved() ? Colors.redAccent : ink))]),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: ListView(padding: const EdgeInsets.all(20), children: [
        FoodArt(recipe: r, height: 210), const SizedBox(height: 20), Text(r.name, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)), Text('${r.category}  •  ${r.minutes} min'), const SizedBox(height: 12), Text(r.description), const SizedBox(height: 20),
        const Text('Ingredients', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        ...List.generate(r.ingredients.length, (i) => CheckboxListTile(contentPadding: EdgeInsets.zero, title: Text(r.ingredients[i], style: TextStyle(decoration: checked.contains(i) ? TextDecoration.lineThrough : null)), value: checked.contains(i), onChanged: (v) => setState(() {if (v == true) {checked.add(i);} else {checked.remove(i);}}))),
        const SizedBox(height: 12), const Text('Instructions', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        ...List.generate(r.steps.length, (i) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('${i+1}. ${r.steps[i]}'))), const SizedBox(height: 18),
        FilledButton(onPressed: () {widget.onCook(); setState(() {});}, style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: ink), child: Text(widget.isCooked() ? '✓ Cooked — undo' : 'Mark as cooked')),
      ]))));
  }
}
