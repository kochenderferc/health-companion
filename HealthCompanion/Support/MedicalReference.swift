import Foundation

// MARK: - Bundled, offline reference lists for autocomplete (ARCHITECTURE.md §10).
// Curated common entries only — not exhaustive. Free-text entry is always allowed,
// so anything not in the list can still be typed. No network is used.

enum MedicalReference {
    /// Common conditions (sorted at use site).
    static let conditions: [String] = [
        "ADHD", "Alzheimer's disease", "Anemia", "Anxiety", "Allergic rhinitis",
        "Asthma", "Atrial fibrillation", "Autism spectrum disorder", "Bipolar disorder",
        "Bronchitis", "Cancer (breast)", "Cancer (colon)", "Cancer (lung)",
        "Cancer (prostate)", "Cancer (skin/melanoma)", "Carpal tunnel syndrome",
        "Cataracts", "Celiac disease", "Chronic fatigue syndrome",
        "Chronic kidney disease", "COPD", "Concussion", "Coronary artery disease",
        "COVID-19", "Crohn's disease", "Deep vein thrombosis", "Depression",
        "Diabetes (type 1)", "Diabetes (type 2)", "Diabetic neuropathy",
        "Diverticulitis", "Eczema", "Endometriosis", "Epilepsy", "Fatty liver disease",
        "Fibromyalgia", "Gallstones", "Gastroesophageal reflux (GERD)",
        "Gestational diabetes", "Glaucoma", "Gout", "Graves' disease",
        "Hashimoto's thyroiditis", "Heart failure", "Hemorrhoids", "Hepatitis B",
        "Hepatitis C", "High cholesterol", "Hyperlipidemia", "Hypertension",
        "Hyperthyroidism", "Hypothyroidism", "Influenza", "Insomnia",
        "Iron deficiency anemia", "Irritable bowel syndrome (IBS)", "Kidney stones",
        "Leukemia", "Lupus", "Lyme disease", "Lymphoma", "Macular degeneration",
        "Measles", "Migraine", "Multiple sclerosis", "Obesity", "Obsessive-compulsive disorder (OCD)",
        "Osteoarthritis", "Osteoporosis", "Pancreatitis", "Parkinson's disease",
        "Peripheral artery disease", "Pneumonia", "Polycystic ovary syndrome (PCOS)",
        "Prediabetes", "Psoriasis", "PTSD", "Rheumatoid arthritis", "Sciatica",
        "Schizophrenia", "Shingles", "Sinusitis", "Sleep apnea", "Stroke",
        "Tinnitus", "Transient ischemic attack (TIA)", "Tuberculosis",
        "Ulcerative colitis", "Urinary tract infection (UTI)", "Varicose veins",
        "Vertigo", "Vitamin B12 deficiency", "Vitamin D deficiency",
        // — additional common conditions —
        "Acne", "Anaphylaxis", "Angina", "Appendicitis", "Bell's palsy",
        "Benign prostatic hyperplasia (BPH)", "Bursitis", "Cardiomyopathy",
        "Cellulitis", "Cervical cancer", "Cluster headache", "Conjunctivitis",
        "Constipation", "Contact dermatitis", "Dementia", "Diabetic retinopathy",
        "Ear infection (otitis media)", "Erectile dysfunction", "Gastritis",
        "Gastroenteritis", "Hay fever", "Hearing loss", "Hiatal hernia",
        "Hives (urticaria)", "Hypoglycemia", "Hypotension", "Interstitial cystitis",
        "Kidney infection (pyelonephritis)", "Laryngitis", "Meniere's disease",
        "Meningitis", "Mononucleosis", "Myocardial infarction (heart attack)",
        "Nasal polyps", "Ovarian cyst", "Pelvic inflammatory disease",
        "Peptic ulcer disease", "Pericarditis", "Plantar fasciitis", "Pre-eclampsia",
        "Prostatitis", "Pulmonary embolism", "Pulmonary fibrosis",
        "Raynaud's phenomenon", "Restless legs syndrome", "Rosacea", "Scoliosis",
        "Seasonal affective disorder", "Sepsis", "Spinal stenosis", "Strep throat",
        "Tendinitis", "Thyroid nodule", "Tonsillitis", "Trigeminal neuralgia",
        "Uterine fibroids", "Vitiligo",
    ]

    /// Common medications (generic name, with a common brand where helpful).
    static let medications: [String] = [
        "Acetaminophen (Tylenol)", "Adalimumab (Humira)", "Albuterol", "Allopurinol",
        "Alprazolam (Xanax)", "Amitriptyline", "Amlodipine", "Amoxicillin",
        "Amphetamine/dextroamphetamine (Adderall)", "Apixaban (Eliquis)", "Aspirin",
        "Atenolol", "Atorvastatin (Lipitor)", "Azithromycin (Z-Pak)", "Budesonide",
        "Bupropion (Wellbutrin)", "Calcium carbonate", "Carbidopa/levodopa",
        "Carvedilol", "Cephalexin", "Cetirizine (Zyrtec)", "Ciprofloxacin",
        "Citalopram (Celexa)", "Clonazepam (Klonopin)", "Clopidogrel (Plavix)",
        "Codeine", "Colchicine", "Diazepam (Valium)", "Diclofenac", "Digoxin",
        "Diltiazem", "Diphenhydramine (Benadryl)", "Doxycycline",
        "Duloxetine (Cymbalta)", "Empagliflozin (Jardiance)", "Escitalopram (Lexapro)",
        "Estradiol", "Famotidine (Pepcid)", "Ferrous sulfate", "Fexofenadine (Allegra)",
        "Finasteride", "Fish oil", "Fluoxetine (Prozac)", "Fluticasone (Flonase)",
        "Folic acid", "Furosemide (Lasix)", "Gabapentin (Neurontin)", "Glipizide",
        "Hydrochlorothiazide", "Hydrocodone/acetaminophen", "Hydroxychloroquine",
        "Ibuprofen (Advil)", "Insulin glargine (Lantus)", "Insulin lispro",
        "Lamotrigine (Lamictal)", "Levetiracetam (Keppra)", "Levothyroxine (Synthroid)",
        "Liraglutide", "Lisinopril", "Loratadine (Claritin)", "Lorazepam (Ativan)",
        "Losartan", "Magnesium", "Melatonin", "Metformin", "Methotrexate",
        "Methylphenidate (Ritalin)", "Metoprolol", "Montelukast (Singulair)",
        "Morphine", "Naproxen (Aleve)", "Nortriptyline", "Omeprazole (Prilosec)",
        "Ondansetron (Zofran)", "Oxycodone", "Pantoprazole (Protonix)", "Penicillin",
        "Pioglitazone", "Prednisone", "Pregabalin (Lyrica)", "Pseudoephedrine (Sudafed)",
        "Rivaroxaban (Xarelto)", "Rosuvastatin (Crestor)", "Semaglutide (Ozempic)",
        "Sertraline (Zoloft)", "Sildenafil (Viagra)", "Simvastatin", "Sitagliptin",
        "Spironolactone", "Tadalafil (Cialis)", "Tamsulosin (Flomax)",
        "Topiramate (Topamax)", "Tramadol", "Trazodone", "Valproate", "Venlafaxine (Effexor)",
        "Vitamin B12", "Vitamin D", "Warfarin (Coumadin)", "Zolpidem (Ambien)",
        // — additional common medications —
        "Acyclovir", "Amiodarone", "Atomoxetine (Strattera)", "Baclofen",
        "Benazepril", "Buprenorphine", "Buspirone", "Cefdinir", "Cefuroxime",
        "Celecoxib (Celebrex)", "Chlorthalidone", "Clindamycin", "Clonidine",
        "Cyclobenzaprine (Flexeril)", "Dapagliflozin (Farxiga)",
        "Dexamethasone", "Dicyclomine", "Dulaglutide (Trulicity)", "Enalapril",
        "Ezetimibe (Zetia)", "Fenofibrate", "Fluconazole (Diflucan)",
        "Fluticasone/salmeterol (Advair)", "Glimepiride", "Guaifenesin (Mucinex)",
        "Hydralazine", "Hydrocortisone", "Hydroxyzine", "Isosorbide", "Ketorolac",
        "Labetalol", "Lansoprazole (Prevacid)", "Latanoprost", "Levocetirizine",
        "Lithium", "Loperamide (Imodium)", "Lovastatin", "Meloxicam", "Memantine",
        "Mesalamine", "Methocarbamol", "Metronidazole (Flagyl)", "Mirtazapine (Remeron)",
        "Mupirocin", "Nifedipine", "Nitroglycerin", "Olanzapine (Zyprexa)",
        "Olmesartan", "Oseltamivir (Tamiflu)", "Oxybutynin", "Paroxetine (Paxil)",
        "Phenytoin", "Potassium chloride", "Pravastatin", "Prazosin",
        "Promethazine (Phenergan)", "Propranolol", "Quetiapine (Seroquel)", "Ramipril",
        "Risperidone (Risperdal)", "Sucralfate", "Sulfamethoxazole/trimethoprim (Bactrim)",
        "Sumatriptan (Imitrex)", "Tamoxifen", "Terazosin",
        "Tizanidine", "Triamcinolone", "Valacyclovir (Valtrex)", "Valsartan",
        "Verapamil", "Vortioxetine (Trintellix)",
    ]

    /// Common allergens (drugs, foods, environmental).
    static let allergens: [String] = [
        "Adhesive / tape", "Almonds", "Aspirin", "Bee/wasp stings", "Cats",
        "Cephalosporins", "Codeine", "Contrast dye (iodine)", "Cow's milk", "Dogs",
        "Dust mites", "Eggs", "Fish", "Gluten / wheat", "Ibuprofen / NSAIDs",
        "Iodine", "Latex", "Mold", "Morphine", "Nickel", "Peanuts", "Penicillin",
        "Pet dander", "Pollen", "Sesame", "Shellfish", "Soy", "Sulfa drugs (sulfonamides)",
        "Tree nuts", "Tetracycline",
    ]

    /// Common journal/symptom tags.
    static let journalTags: [String] = [
        "anxiety", "back pain", "bloating", "checkup", "cough", "cramps",
        "dizziness", "fatigue", "fever", "headache", "insomnia", "joint pain",
        "medication side effect", "migraine", "nausea", "neck pain", "post-workout",
        "rash", "shortness of breath", "sleep", "sore throat", "stress",
    ]
}
