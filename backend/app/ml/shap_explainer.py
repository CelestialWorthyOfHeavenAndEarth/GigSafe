"""
SHAP Explainability Wrapper
Provides human-readable explanations for ML decisions.
"""

from typing import Dict, List


def explain_premium(shap_values: Dict[str, float], language: str = "en") -> List[dict]:
    """
    Convert SHAP values into human-readable explanations.
    Supports: en, te, hi, ta
    """
    explanations = {
        "en": {
            "base_rate": "Base premium rate for your coverage tier",
            "zone_risk": "Risk level of your delivery zone",
            "seasonal_risk": "Seasonal weather risk adjustment",
            "coverage_tier": "Your selected coverage level",
            "no_claim_discount": "Discount for claim-free weeks",
            "working_hours": "Peak hours working pattern adjustment",
        },
        "te": {
            "base_rate": "మీ కవరేజ్ టైర్ కోసం బేస్ ప్రీమియం రేటు",
            "zone_risk": "మీ డెలివరీ జోన్ రిస్క్ లెవెల్",
            "seasonal_risk": "సీజనల్ వాతావరణ రిస్క్ సర్దుబాటు",
            "coverage_tier": "మీరు ఎంచుకున్న కవరేజ్ స్థాయి",
            "no_claim_discount": "క్లెయిమ్-ఫ్రీ వారాలకు తగ్గింపు",
            "working_hours": "పీక్ అవర్స్ పని విధానం సర్దుబాటు",
        },
        "hi": {
            "base_rate": "आपके कवरेज टियर का बेस प्रीमियम दर",
            "zone_risk": "आपके डिलीवरी ज़ोन का जोखिम स्तर",
            "seasonal_risk": "मौसमी मौसम जोखिम समायोजन",
            "coverage_tier": "आपका चुना हुआ कवरेज स्तर",
            "no_claim_discount": "बिना क्लेम वाले हफ्तों के लिए छूट",
            "working_hours": "पीक समय कार्य पैटर्न समायोजन",
        },
        "ta": {
            "base_rate": "உங்கள் கவரேஜ் நிலைக்கான அடிப்படை பிரீமியம் விகிதம்",
            "zone_risk": "உங்கள் டெலிவரி மண்டல ஆபத்து நிலை",
            "seasonal_risk": "பருவகால வானிலை ஆபத்து சரிசெய்தல்",
            "coverage_tier": "நீங்கள் தேர்ந்தெடுத்த கவரேஜ் நிலை",
            "no_claim_discount": "கோரிக்கை இல்லாத வாரங்களுக்கு தள்ளுபடி",
            "working_hours": "உச்ச நேர வேலை முறை சரிசெய்தல்",
        },
    }

    lang_map = explanations.get(language, explanations["en"])

    result = []
    for factor, value in shap_values.items():
        direction = "increases" if value > 0 else "decreases" if value < 0 else "no effect on"
        result.append({
            "factor": factor,
            "shap_value": value,
            "direction": direction,
            "explanation": lang_map.get(factor, factor),
            "abs_contribution": abs(value),
        })

    # Sort by absolute contribution (highest impact first)
    result.sort(key=lambda x: x["abs_contribution"], reverse=True)
    return result


def explain_fraud_decision(signals: list, language: str = "en") -> dict:
    """Generate human-readable fraud decision explanation."""
    fired = [s for s in signals if s.get("fired", False)]
    total_score = sum(s.get("weight", 0) for s in fired)

    if language == "te":
        if total_score <= 35:
            summary = "మీ క్లెయిమ్ ఆటోమేటిక్‌గా ఆమోదించబడింది"
        elif total_score <= 65:
            summary = "మీ క్లెయిమ్‌కు ఒక చిన్న ధృవీకరణ అవసరం"
        else:
            summary = "మీ క్లెయిమ్ సమీక్ష కోసం ఫ్లాగ్ చేయబడింది, 50% అడ్వాన్స్ ప్రాసెస్ అవుతోంది"
    elif language == "hi":
        if total_score <= 35:
            summary = "आपका क्लेम स्वचालित रूप से स्वीकृत हो गया है"
        elif total_score <= 65:
            summary = "आपके क्लेम को एक छोटे सत्यापन की आवश्यकता है"
        else:
            summary = "आपका क्लेम समीक्षा के लिए चिह्नित है, 50% अग्रिम प्रक्रियाधीन है"
    else:
        if total_score <= 35:
            summary = "Your claim has been automatically approved"
        elif total_score <= 65:
            summary = "Your claim needs a quick verification"
        else:
            summary = "Your claim is flagged for review, 50% advance is being processed"

    return {
        "summary": summary,
        "score": total_score,
        "signals_fired": len(fired),
        "total_signals": len(signals),
    }
