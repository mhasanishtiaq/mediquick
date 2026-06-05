import '../models/medicine.dart';

const List<Medicine> kMedicineList = [
  // ── Analgesics ────────────────────────────────────────────────────────────
  Medicine(name: 'Paracetamol 500mg', price: 25, category: 'Analgesic', unit: 'tablet'),
  Medicine(name: 'Paracetamol Syrup 120mg/5ml', price: 85, category: 'Analgesic', unit: 'bottle'),
  Medicine(name: 'Tramadol 50mg', price: 65, category: 'Analgesic', unit: 'capsule'),
  Medicine(name: 'Aspirin 75mg', price: 20, category: 'Analgesic', unit: 'tablet'),

  // ── Antibiotics ───────────────────────────────────────────────────────────
  Medicine(name: 'Amoxicillin 250mg', price: 85, category: 'Antibiotic', unit: 'capsule'),
  Medicine(name: 'Amoxicillin 500mg', price: 130, category: 'Antibiotic', unit: 'capsule'),
  Medicine(name: 'Azithromycin 250mg', price: 120, category: 'Antibiotic', unit: 'tablet'),
  Medicine(name: 'Azithromycin 500mg', price: 200, category: 'Antibiotic', unit: 'tablet'),
  Medicine(name: 'Metronidazole 400mg', price: 35, category: 'Antibiotic', unit: 'tablet'),
  Medicine(name: 'Ciprofloxacin 500mg', price: 95, category: 'Antibiotic', unit: 'tablet'),
  Medicine(name: 'Doxycycline 100mg', price: 70, category: 'Antibiotic', unit: 'capsule'),
  Medicine(name: 'Clarithromycin 500mg', price: 180, category: 'Antibiotic', unit: 'tablet'),

  // ── Anti-inflammatory ─────────────────────────────────────────────────────
  Medicine(name: 'Ibuprofen 400mg', price: 45, category: 'Anti-inflammatory', unit: 'tablet'),
  Medicine(name: 'Ibuprofen 600mg', price: 60, category: 'Anti-inflammatory', unit: 'tablet'),
  Medicine(name: 'Diclofenac 50mg', price: 40, category: 'Anti-inflammatory', unit: 'tablet'),
  Medicine(name: 'Diclofenac Gel 1%', price: 130, category: 'Anti-inflammatory', unit: 'tube'),
  Medicine(name: 'Naproxen 500mg', price: 75, category: 'Anti-inflammatory', unit: 'tablet'),

  // ── Antihistamines ────────────────────────────────────────────────────────
  Medicine(name: 'Cetirizine 10mg', price: 30, category: 'Antihistamine', unit: 'tablet'),
  Medicine(name: 'Loratadine 10mg', price: 40, category: 'Antihistamine', unit: 'tablet'),
  Medicine(name: 'Fexofenadine 120mg', price: 90, category: 'Antihistamine', unit: 'tablet'),
  Medicine(name: 'Chlorphenamine 4mg', price: 20, category: 'Antihistamine', unit: 'tablet'),

  // ── Antidiabetics ─────────────────────────────────────────────────────────
  Medicine(name: 'Metformin 500mg', price: 60, category: 'Antidiabetic', unit: 'tablet'),
  Medicine(name: 'Metformin 1000mg', price: 95, category: 'Antidiabetic', unit: 'tablet'),
  Medicine(name: 'Glibenclamide 5mg', price: 45, category: 'Antidiabetic', unit: 'tablet'),
  Medicine(name: 'Insulin Glargine 100IU', price: 850, category: 'Antidiabetic', unit: 'vial'),
  Medicine(name: 'Sitagliptin 100mg', price: 320, category: 'Antidiabetic', unit: 'tablet'),

  // ── Antacids / GI ─────────────────────────────────────────────────────────
  Medicine(name: 'Omeprazole 20mg', price: 75, category: 'Antacid', unit: 'capsule'),
  Medicine(name: 'Omeprazole 40mg', price: 110, category: 'Antacid', unit: 'capsule'),
  Medicine(name: 'Pantoprazole 40mg', price: 95, category: 'Antacid', unit: 'tablet'),
  Medicine(name: 'Esomeprazole 20mg', price: 130, category: 'Antacid', unit: 'capsule'),
  Medicine(name: 'Antacid Suspension', price: 65, category: 'Antacid', unit: 'bottle'),

  // ── Respiratory ───────────────────────────────────────────────────────────
  Medicine(name: 'Salbutamol Inhaler 100mcg', price: 350, category: 'Respiratory', unit: 'inhaler'),
  Medicine(name: 'Montelukast 10mg', price: 150, category: 'Respiratory', unit: 'tablet'),
  Medicine(name: 'Theophylline 200mg', price: 55, category: 'Respiratory', unit: 'tablet'),
  Medicine(name: 'Budesonide Inhaler', price: 550, category: 'Respiratory', unit: 'inhaler'),

  // ── Cardiovascular ────────────────────────────────────────────────────────
  Medicine(name: 'Atorvastatin 10mg', price: 90, category: 'Cardiovascular', unit: 'tablet'),
  Medicine(name: 'Atorvastatin 20mg', price: 130, category: 'Cardiovascular', unit: 'tablet'),
  Medicine(name: 'Losartan 50mg', price: 80, category: 'Cardiovascular', unit: 'tablet'),
  Medicine(name: 'Amlodipine 5mg', price: 60, category: 'Cardiovascular', unit: 'tablet'),
  Medicine(name: 'Bisoprolol 5mg', price: 110, category: 'Cardiovascular', unit: 'tablet'),
  Medicine(name: 'Lisinopril 10mg', price: 75, category: 'Cardiovascular', unit: 'tablet'),

  // ── Vitamins & Supplements ────────────────────────────────────────────────
  Medicine(name: 'Vitamin C 500mg', price: 40, category: 'Vitamins & Supplements', unit: 'tablet'),
  Medicine(name: 'Vitamin D3 1000IU', price: 80, category: 'Vitamins & Supplements', unit: 'capsule'),
  Medicine(name: 'Calcium + Vitamin D3', price: 160, category: 'Vitamins & Supplements', unit: 'tablet'),
  Medicine(name: 'Multivitamin Capsules', price: 200, category: 'Vitamins & Supplements', unit: 'capsule'),
  Medicine(name: 'Zinc 20mg', price: 55, category: 'Vitamins & Supplements', unit: 'tablet'),
  Medicine(name: 'Iron + Folic Acid', price: 70, category: 'Vitamins & Supplements', unit: 'tablet'),

  // ── Cough & Cold ──────────────────────────────────────────────────────────
  Medicine(name: 'Dextromethorphan Syrup', price: 110, category: 'Cough & Cold', unit: 'bottle'),
  Medicine(name: 'Ambroxol 30mg', price: 45, category: 'Cough & Cold', unit: 'tablet'),
  Medicine(name: 'Pseudoephedrine 60mg', price: 35, category: 'Cough & Cold', unit: 'tablet'),
  Medicine(name: 'Bromhexine Syrup', price: 90, category: 'Cough & Cold', unit: 'bottle'),

  // ── Antianxiety / CNS ─────────────────────────────────────────────────────
  Medicine(name: 'Clonazepam 0.5mg', price: 55, category: 'Antianxiety', unit: 'tablet'),
  Medicine(name: 'Alprazolam 0.25mg', price: 40, category: 'Antianxiety', unit: 'tablet'),
  Medicine(name: 'Sertraline 50mg', price: 120, category: 'Antianxiety', unit: 'tablet'),

  // ── Diuretics ─────────────────────────────────────────────────────────────
  Medicine(name: 'Hydrochlorothiazide 25mg', price: 20, category: 'Diuretic', unit: 'tablet'),
  Medicine(name: 'Furosemide 40mg', price: 30, category: 'Diuretic', unit: 'tablet'),
  Medicine(name: 'Spironolactone 25mg', price: 65, category: 'Diuretic', unit: 'tablet'),
];

List<String> get kCategories {
  final cats = kMedicineList.map((m) => m.category).toSet().toList();
  cats.sort();
  return cats;
}
