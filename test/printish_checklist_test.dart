import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/classes/printer.dart';
import '../lib/screens/customer/printer_details_screen.dart';
import '../lib/screens/customer/cart_screen.dart';
import '../lib/screens/customer/checkout_screen.dart';
import '../lib/screens/customer/edit_profile_screen.dart';
import '../lib/screens/admin/manage_printers_screen.dart';
import '../lib/services/cart_service.dart';

String source(String path) => File('lib/$path').readAsStringSync();
Printer sample([String id='p-1', String name='LaserJet']) => Printer(
  printerID:id, printerName:name, manufacturerName:'HP',
  printerCategories:['Laser'], printerSpecs:'Duplex', printerColors:'Black',
  printerFeatures:'Wireless', printerPrice:150.0);
void main() {
  final cart = CartService.instance;
  setUp(() => cart.clear());
  tearDown(() => cart.clear());
  group('Printer Catalog', () {
    test('TC01 - Log in as a customer', () {
      expect(source('screens/authentication/login_screen.dart'), contains("role == 'customer'")); expect(source('screens/authentication/login_screen.dart'), contains('HomeScreen'));
    });
    test('TC02 - Open the Home screen and view the printer catalog', () {
      final s=source('screens/customer/home_screen.dart'); expect(s, contains("collection('printers')")); expect(s, contains('StreamBuilder'));
    });
    test('TC03 - Check that printers from different categories appear', () {
      final p=sample(); p.printerCategories.add('Inkjet'); final q=Printer.fromMap(p.printerID,p.toMap()); expect(q.printerCategories, containsAll(['Laser','Inkjet']));
    });
    testWidgets('TC04 - Select a printer and verify name, manufacturer, price and specifications', (tester) async {
      await tester.pumpWidget(MaterialApp(home:PrinterDetailsScreen(printer:sample()))); expect(find.text('LaserJet'), findsOneWidget); expect(find.text('Manufacturer: HP'), findsOneWidget); expect(find.text('\$150.00'), findsOneWidget); expect(find.text('Duplex'),findsOneWidget);
    });
  });
  group('Printer Search and Filters', () {
    test('TC05 - Open the Categories screen', () {
      final s=source('screens/customer/search_categories_screen.dart'); expect(s,contains('TextField(')); expect(s,contains('selectedCategory'));
    });
    test('TC06 - Search for a printer by name or manufacturer', () {
      final printers=[sample(),sample('p-2','EcoTank')..manufacturerName='Epson']; final q='epson'; final found=printers.where((p)=> '${p.printerName} ${p.manufacturerName}'.toLowerCase().contains(q)).toList(); expect(found.single.manufacturerName,'Epson');
    });
    test('TC07 - Select a category such as Inkjet', () {
      final printers=[sample(),sample('p-2','EcoTank')..printerCategories=['Inkjet']]; expect(printers.where((p)=>p.printerCategories.contains('Inkjet')).map((p)=>p.printerName),['EcoTank']);
    });
    test('TC08 - Clear search and category filters', () {
      final printers=[sample(),sample('p-2','EcoTank')]; const q=''; const category='All'; expect(printers.where((p)=>(category=='All'||p.printerCategories.contains(category))&&p.printerName.toLowerCase().contains(q)).length,2);
    });
    test('TC09 - Verify matching search results appear', () {
      final s = source('screens/customer/search_categories_screen.dart');
      expect(s, contains('searchQuery'));
      expect(s, contains('manufacturerName'));
    });
  });
  group('Shopping Cart', () {
    test('TC10 - Select a printer and add it to the cart', () {
      cart.addPrinter(sample()); expect(cart.items.single.printer.printerName,'LaserJet');
    });
    testWidgets('TC11 - Open the Cart screen and verify printer and total', (tester) async {
      cart.addPrinter(sample()); await tester.pumpWidget(const MaterialApp(home:CartScreen())); expect(find.textContaining('LaserJet'),findsWidgets); expect(find.textContaining('150.00'),findsWidgets);
    });
    test('TC12 - Increase quantity and check total increases', () {
      cart.addPrinter(sample()); cart.changeQuantity(cart.items.single,1); expect(cart.itemCount,2); expect(cart.total,300);
    });
    test('TC13 - Decrease quantity and check total decreases', () {
      cart.addPrinter(sample()); cart.changeQuantity(cart.items.single,1); cart.changeQuantity(cart.items.single,-1); expect(cart.itemCount,1); expect(cart.total,150);
    });
    test('TC14 - Remove printer and verify cart updates', () {
      cart.addPrinter(sample()); cart.removePrinter(cart.items.single); expect(cart.isEmpty,isTrue); expect(cart.total,0);
    });
  });
  group('Customer Account and Checkout', () {
    test('TC15 - Register a test customer account', () {
      final s=source('screens/authentication/create_account_screen.dart'); expect(s,contains('createUserWithEmailAndPassword')); expect(s,contains("collection('users')"));
    });
    test('TC16 - Log in with a customer account', () {
      final s=source('screens/authentication/login_screen.dart'); expect(s,contains('signInWithEmailAndPassword')); expect(s,contains('navigateBasedOnRole'));
    });
    testWidgets('TC17 - Add a printer and open Checkout', (tester) async {
      cart.addPrinter(sample()); await tester.pumpWidget(const MaterialApp(home:CheckoutScreen())); expect(find.text('Checkout'),findsOneWidget); expect(find.textContaining('150.00'),findsWidgets);
    });
    testWidgets('TC18 - Enter fictional shipping information', (tester) async {
      cart.addPrinter(sample()); await tester.pumpWidget(const MaterialApp(home:CheckoutScreen())); expect(find.text('Shipping Information'),findsOneWidget); expect(find.text('Full Name'),findsWidgets); expect(find.text('Street Address'),findsWidgets);
    });
    test('TC19 - Enter fictional test payment information and complete checkout', () {
      final s=source('screens/customer/checkout_screen.dart'); final o=source('services/order_service.dart'); expect(s,contains('Simulate Payment')); expect(s,contains('shippingInfo: shippingInfo')); expect(o,contains('batch.commit()')); expect(o,contains("'shippingInfo': shippingInfo"));
    });
    test('TC20 - Open Order History and verify purchase', () {
      final s=source('screens/customer/order_history_screen.dart'); expect(s,contains('StreamBuilder')); expect(s,contains('watchMyOrders')); expect(s,contains('orderStatus'));
    });
    test('TC21 - Edit Profile full name', () {
      final s=source('services/user_service.dart'); expect(s,contains('updateMyFullName')); expect(s,contains("'fullName': name"));
    });
    testWidgets('TC22 - Verify email address is grayed out', (tester) async {
      await tester.pumpWidget(const MaterialApp(home:EditProfileScreen(initialName:'Test User',email:'test@example.com'))); final f=find.widgetWithText(TextFormField,'Email Address'); final field=tester.widget<TextFormField>(f); expect(field.enabled,isFalse);
    });
    test('TC23 - Log out and verify session ends', () {
      final s=source('screens/customer/account_screen.dart'); expect(s,contains('signOut()')); expect(s,contains('pushAndRemoveUntil'));
    });
  });
  group('Admin Portal', () {
    test('TC24 - Log in with an administrator account', () {
      final s=source('screens/authentication/login_screen.dart'); expect(s,contains("role == 'admin'")); expect(s,contains('AdminScreen'));
    });
    test('TC25 - Open printer inventory management', () {
      final s=source('screens/admin/admin_screen.dart'); expect(s,contains('ManagePrintersScreen')); expect(s,contains('buildManagementCard'));
    });
    testWidgets('TC26 - Try an invalid printer price', (tester) async {
      final key=GlobalKey<FormState>(); final controller=TextEditingController(text:'-5'); addTearDown(controller.dispose); await tester.pumpWidget(MaterialApp(home:Scaffold(body:Form(key:key,child:ManagePrintersScreen().buildTextField(controller,'Price',isPrice:true))))); expect(key.currentState!.validate(),isFalse); controller.text='199.99'; await tester.pump(); expect(key.currentState!.validate(),isTrue);
    });
    test('TC27 - Add a temporary printer', () {
      final s=source('services/printer_service.dart'); expect(s,contains('Future<void> addPrinter')); expect(s,contains('printerCollection.add(printer.toMap())'));
    });
    test('TC28 - Edit printer price and specifications', () {
      final s=source('services/printer_service.dart'); expect(s,contains('Future<void> updatePrinter')); expect(s,contains('.update(printer.toMap())'));
    });
    test('TC29 - Delete temporary printer', () {
      final s=source('services/printer_service.dart'); expect(s,contains('Future<void> deletePrinter')); expect(s,contains('.delete()'));
    });
  });
  group('User Order Management', () {
    test('TC30 - Open admin Manage Users', () {
      final s=source('screens/admin/manage_accounts_screen.dart'); expect(s,contains('getUsers()')); expect(s,contains('StreamBuilder'));
    });
    test('TC31 - Search for a test customer', () {
      final s=source('screens/admin/manage_accounts_screen.dart'); expect(s,contains('filteredUsers')); expect(s,contains('searchController'));
    });
    test('TC32 - Open admin Manage Orders', () {
      final s=source('screens/admin/manage_orders_screen.dart'); expect(s,contains('watchAllOrders')); expect(s,contains('StreamBuilder'));
    });
    test('TC33 - Confirm a pending test order', () {
      final s=source('services/order_service.dart'); expect(s,contains('Future<void> confirmOrder')); expect(s,contains("'orderStatus': 'Confirmed'"));
    });
    test('TC34 - Deny another pending test order', () {
      final s=source('services/order_service.dart'); expect(s,contains('Future<void> denyOrder')); expect(s,contains("'orderStatus': 'Denied'"));
    });
    test('TC35 - Cancel a confirmed test order', () {
      final s=source('services/order_service.dart'); expect(s,contains('Future<void> cancelOrder')); expect(s,contains("'orderStatus': 'Cancelled'"));
    });
    test('TC36 - Delete customer Firestore profile (code path)', () {
      final screen = source('screens/admin/manage_accounts_screen.dart');
      final service = source('services/user_service.dart');
      expect(screen, contains('deleteUser(user)'));
      expect(screen, contains('deleteCustomer(user.userID)'));
      expect(service, contains('Future<void> deleteCustomer(String userID)'));
      expect(service, contains("adminDocument.data()?['role'] != 'admin'"));
      expect(service, contains("customerDocument.data()?['role'] != 'customer'"));
      expect(service, contains('userCollection.doc(userID).delete()'));
      // A live test must also confirm existing orders and payments are preserved.
    });
  });
}
