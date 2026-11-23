"use client";

import React, { useEffect, useState, useCallback } from "react";
import { supabase, SUPABASE_URL } from "@/lib/supabase";
import {
  ShieldCheck,
  UserCheck,
  Clock,
  XCircle,
  FileText,
  Droplets,
  Calendar,
  AlertTriangle,
  Plus,
  RefreshCw,
  Trash2,
  CheckCircle2,
  Search,
  Building2,
  Award,
  Sparkles,
  BookOpen,
  HeartHandshake,
  Activity,
  Stethoscope,
  Send,
  Eye,
  GraduationCap,
  Mail,
  Phone,
  ExternalLink,
  ZoomIn,
  ZoomOut,
  X,
  Video,
  FileCheck2,
  ClipboardCheck,
} from "lucide-react";

type TabKey =
  | "overview"
  | "doctors"
  | "community"
  | "blood"
  | "appointments";

interface DoctorProfile {
  user_id: string;
  full_name: string;
  email?: string;
  phone?: string;
  bmdc_number: string;
  specialty: string;
  degrees: string;
  designation: string;
  medical_institution?: string;
  consultation_mode?: string;
  experience_years: number;
  chamber_hospital: string;
  chamber_area: string;
  chamber_room: string;
  visiting_days: string[] | string;
  visiting_start_time: string;
  visiting_end_time: string;
  new_patient_fee: number;
  follow_up_fee: number;
  verification_status: "unverified" | "pending" | "verified" | "rejected";
  verification_docs: string[];
  avatar_url?: string | null;
  verification_submitted_at?: string | null;
  rejection_reason?: string | null;
  about_bio: string;
  rating: number;
  reviews_count: number;
  created_at?: string;
  updated_at?: string;
}

interface ParsedVerificationDoc {
  label: string;
  url: string | null;
  raw: string;
  isImage: boolean;
}

function parseVerificationDocs(docs: string[] | null | undefined): ParsedVerificationDoc[] {
  if (!Array.isArray(docs)) return [];
  return docs.map((entry, idx) => {
    const parts = entry.split("|");
    if (parts.length === 2 && parts[1].startsWith("http")) {
      const url = parts[1].trim();
      const lower = url.toLowerCase();
      const isImage =
        lower.endsWith(".jpg") ||
        lower.endsWith(".jpeg") ||
        lower.endsWith(".png") ||
        lower.endsWith(".webp") ||
        lower.includes("/doctor-verification-docs/");
      return {
        label: parts[0].trim() || `Document ${idx + 1}`,
        url,
        raw: entry,
        isImage,
      };
    }
    if (entry.startsWith("http")) {
      return {
        label: `Certificate ${idx + 1}`,
        url: entry,
        raw: entry,
        isImage: !entry.toLowerCase().endsWith(".pdf"),
      };
    }
    return {
      label: entry,
      url: null,
      raw: entry,
      isImage: false,
    };
  });
}

function formatDateTime(iso: string | null | undefined): string {
  if (!iso) return "Not submitted yet";
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return iso;
  return d.toLocaleString("en-GB", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  });
}

interface CommunityPost {
  id: string;
  title: string;
  excerpt: string;
  topic: string;
  topic_badge: string;
  author_id: string;
  author_name: string;
  author_role: string;
  author_is_doctor: boolean;
  author_avatar: string;
  published_date: string;
  reading_time_minutes: number;
  cover_image_asset: string;
  intro: string;
  sections: Array<{
    heading: string;
    body: string;
    bulletPoints?: string[];
  }>;
  takeaway: string;
  like_count: number;
  comments: Array<Record<string, unknown>>;
  created_at?: string;
}

interface BloodRequestRow {
  id: string;
  patient_name: string;
  blood_group: string;
  units_needed: number;
  urgency: string;
  hospital_name: string;
  area: string;
  contact_phone: string;
  status: string;
  created_at: string;
}

interface DonationOfferRow {
  id: string;
  request_id: string;
  donor_name: string;
  donor_blood_group: string;
  donor_phone: string;
  status: string;
  progress_stage: string | null;
  is_flagged_fraud: boolean;
  fraud_reason: string | null;
  created_at: string;
}

interface AppointmentRow {
  id: string;
  doctor_id: string;
  doctor_name: string;
  doctor_specialty: string;
  patient_id: string;
  patient_name: string;
  patient_phone: string;
  appointment_date: string;
  time_slot: string;
  serial_number: number;
  consultation_type: string;
  fee_paid: number;
  status: string;
  rating: number | null;
  review_comment: string | null;
}

const TOPIC_OPTIONS = [
  {
    value: "everydayWellness",
    label: "Everyday Wellness (দৈনন্দিন স্বাস্থ্য)",
    defaultBadge: "Preventive Care",
  },
  {
    value: "bloodDonation",
    label: "Blood Donation (রক্তদান ও রিকভারি)",
    defaultBadge: "Donor Health",
  },
  {
    value: "nutrition",
    label: "Nutrition & Diet (পুষ্টি ও খাদ্যাভ্যাস)",
    defaultBadge: "Clinical Nutrition",
  },
  {
    value: "familyHealth",
    label: "Family & Child Health (পরিবার ও শিশু স্বাস্থ্য)",
    defaultBadge: "Pediatrics & Family",
  },
  {
    value: "mentalWellbeing",
    label: "Mental Wellbeing (মানসিক স্বাস্থ্য ও ঘুম)",
    defaultBadge: "Mind & Sleep",
  },
];

const COVER_PRESETS = [
  {
    value: "assets/images/post_bp_habits.jpg",
    label: "Heart & Blood Pressure Care (BP Habits)",
  },
  {
    value: "assets/images/post_blood_donation.jpg",
    label: "Blood Donation & Hemoglobin Recovery",
  },
  {
    value: "assets/images/post_child_fever.jpg",
    label: "Child Fever & Family Care",
  },
  {
    value: "assets/images/post_Iron_rich_foods.jpg",
    label: "Iron-Rich Nutrition & Healthy Diet",
  },
  {
    value: "assets/images/post_sleep_stress.jpg",
    label: "Sleep, Stress & Mental Wellbeing",
  },
];

export default function ArunivoAdminDashboard() {
  const [activeTab, setActiveTab] = useState<TabKey>("doctors");
  const [loading, setLoading] = useState<boolean>(true);
  const [actionBusy, setActionBusy] = useState<string | null>(null);
  const [toastMessage, setToastMessage] = useState<{
    type: "success" | "error" | "info";
    text: string;
  } | null>(null);

  // Data states
  const [doctors, setDoctors] = useState<DoctorProfile[]>([]);
  const [posts, setPosts] = useState<CommunityPost[]>([]);
  const [bloodRequests, setBloodRequests] = useState<BloodRequestRow[]>([]);
  const [donationOffers, setDonationOffers] = useState<DonationOfferRow[]>([]);
  const [appointments, setAppointments] = useState<AppointmentRow[]>([]);

  // Doctor filter & full verification inspector states
  const [doctorFilter, setDoctorFilter] = useState<
    "all" | "pending" | "verified" | "other"
  >("all");
  const [doctorSearch, setDoctorSearch] = useState<string>("");
  const [showAddDoctorModal, setShowAddDoctorModal] = useState<boolean>(false);
  const [selectedDoctorForReview, setSelectedDoctorForReview] =
    useState<DoctorProfile | null>(null);
  const [reviewRejectionNote, setReviewRejectionNote] = useState<string>("");
  const [reviewChecklist, setReviewChecklist] = useState<{
    bmdcMatch: boolean;
    certificateClear: boolean;
    degreeValid: boolean;
    portraitValid: boolean;
  }>({
    bmdcMatch: false,
    certificateClear: false,
    degreeValid: false,
    portraitValid: false,
  });
  const [lightboxMedia, setLightboxMedia] = useState<{
    title: string;
    url: string;
  } | null>(null);
  const [lightboxZoom, setLightboxZoom] = useState<number>(1);

  // New Doctor Form
  const [newDocName, setNewDocName] = useState("Dr. Mahmudul Hasan");
  const [newDocBmdc, setNewDocBmdc] = useState("A-54892");
  const [newDocSpecialty, setNewDocSpecialty] = useState("Cardiology");
  const [newDocDegrees, setNewDocDegrees] = useState(
    "MBBS (DMC), FCPS (Medicine), MD (Cardiology)"
  );
  const [newDocDesignation, setNewDocDesignation] = useState(
    "Associate Professor & Senior Consultant"
  );
  const [newDocExperience, setNewDocExperience] = useState(14);
  const [newDocHospital, setNewDocHospital] = useState(
    "Square Hospitals Ltd."
  );
  const [newDocArea, setNewDocArea] = useState("Panthapath, Dhaka");
  const [newDocRoom, setNewDocRoom] = useState("Room 412 (Block B)");
  const [newDocNewFee, setNewDocNewFee] = useState(1200);
  const [newDocFollowUpFee, setNewDocFollowUpFee] = useState(800);
  const [newDocInitialStatus, setNewDocInitialStatus] = useState<
    "pending" | "verified"
  >("pending");

  // Community Post Composer States
  const [postTitle, setPostTitle] = useState("");
  const [postTopic, setPostTopic] = useState("everydayWellness");
  const [postBadge, setPostBadge] = useState("Internal Medicine");
  const [postAuthorName, setPostAuthorName] = useState(
    "Dr. Farhana Rahman (Arunivo Medical Board)"
  );
  const [postAuthorRole, setPostAuthorRole] = useState(
    "Senior Consultant, Internal Medicine"
  );
  const [postAuthorIsDoctor, setPostAuthorIsDoctor] = useState(true);
  const [postCoverAsset, setPostCoverAsset] = useState(
    "assets/images/post_bp_habits.jpg"
  );
  const [postReadingMinutes, setPostReadingMinutes] = useState(4);
  const [postExcerpt, setPostExcerpt] = useState("");
  const [postIntro, setPostIntro] = useState("");
  const [postSectionHeading, setPostSectionHeading] = useState(
    "কখন দ্রুত চিকিৎসকের পরামর্শ নেবেন এবং করণীয় কী?"
  );
  const [postSectionBody, setPostSectionBody] = useState("");
  const [postSectionBullets, setPostSectionBullets] = useState("");
  const [postTakeaway, setPostTakeaway] = useState("");

  const showToast = (
    text: string,
    type: "success" | "error" | "info" = "success"
  ) => {
    setToastMessage({ text, type });
    setTimeout(() => {
      setToastMessage((prev) => (prev?.text === text ? null : prev));
    }, 4500);
  };

  const fetchAllData = useCallback(async () => {
    setLoading(true);
    try {
      const [
        docRes,
        postRes,
        bloodRes,
        offerRes,
        apptRes,
      ] = await Promise.all([
        supabase
          .from("doctor_profiles")
          .select("*")
          .order("updated_at", { ascending: false }),
        supabase
          .from("community_posts")
          .select("*")
          .order("created_at", { ascending: false }),
        supabase
          .from("blood_requests")
          .select("*")
          .order("created_at", { ascending: false })
          .limit(30),
        supabase
          .from("donation_offers")
          .select("*")
          .order("created_at", { ascending: false })
          .limit(30),
        supabase
          .from("appointments")
          .select("*")
          .order("created_at", { ascending: false })
          .limit(30),
      ]);

      if (docRes.data) setDoctors(docRes.data as DoctorProfile[]);
      if (postRes.data) setPosts(postRes.data as CommunityPost[]);
      if (bloodRes.data) setBloodRequests(bloodRes.data as BloodRequestRow[]);
      if (offerRes.data) setDonationOffers(offerRes.data as DonationOfferRow[]);
      if (apptRes.data) setAppointments(apptRes.data as AppointmentRow[]);
    } catch (err) {
      console.error("Failed to fetch admin data:", err);
      showToast("ডাটাবেস থেকে তথ্য লোড করতে সমস্যা হয়েছে।", "error");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchAllData();
  }, [fetchAllData]);

  // ---------------------------------------------------------------------------
  // DOCTOR VERIFICATION ACTIONS
  // ---------------------------------------------------------------------------
  const openDoctorReviewModal = (doc: DoctorProfile) => {
    setSelectedDoctorForReview(doc);
    setReviewRejectionNote(doc.rejection_reason || "");
    setReviewChecklist({
      bmdcMatch: doc.verification_status === "verified",
      certificateClear: doc.verification_status === "verified",
      degreeValid: doc.verification_status === "verified",
      portraitValid: doc.verification_status === "verified",
    });
  };

  const openLightbox = (title: string, url: string) => {
    setLightboxZoom(1);
    setLightboxMedia({ title, url });
  };

  const handleDoctorStatusChange = async (
    doc: DoctorProfile,
    newStatus: "verified" | "pending" | "rejected",
    explicitRejectionReason?: string
  ) => {
    let rejectionReason: string | null = null;
    if (newStatus === "rejected") {
      if (explicitRejectionReason !== undefined) {
        rejectionReason =
          explicitRejectionReason.trim() ||
          "BMDC registration number or certificate photo is unclear. Please resubmit.";
      } else {
        const entered = window.prompt(
          "রিজেকশনের কারণ লিখুন (ডাক্তার তাঁর অ্যাপে এই মেসেজ দেখতে পাবেন):",
          "BMDC registration number or certificate photo is unclear. Please resubmit."
        );
        if (entered === null) return; // Admin cancelled
        rejectionReason = entered.trim() || null;
      }
    }

    setActionBusy(`doc-${doc.user_id}`);
    try {
      const { error } = await supabase
        .from("doctor_profiles")
        .update({
          verification_status: newStatus,
          rejection_reason: newStatus === "rejected" ? rejectionReason : null,
          updated_at: new Date().toISOString(),
        })
        .eq("user_id", doc.user_id);

      if (error) throw error;

      // Also notify the doctor inside the app's Notification Center
      const notifTitle =
        newStatus === "verified"
          ? "✅ BMDC প্রোফাইল ভেরিফাইড হয়েছে!"
          : newStatus === "rejected"
          ? "⚠️ BMDC ভেরিফিকেশন আপডেট প্রয়োজন"
          : "⏳ প্রোফাইল রিভিউ স্ট্যাটাস আপডেট";

      const notifBody =
        newStatus === "verified"
          ? `অভিনন্দন ${doc.full_name}! অ্যাডমিন আপনার BMDC (${
              doc.bmdc_number || "Reg"
            }) প্রোফাইল ভেরিফাই করেছেন। এখন থেকে অ্যাপের Doctor List-এ রোগীরা আপনাকে দেখতে ও অ্যাপয়েন্টমেন্ট বুক করতে পারবেন।`
          : newStatus === "rejected"
          ? `আপনার BMDC ভেরিফিকেশন আবেদনটি রিজেক্ট করা হয়েছে। কারণ: ${
              rejectionReason || "সঠিক BMDC নম্বর ও সার্টিফিকেট দিয়ে পুনরায় সাবমিট করুন।"
            }`
          : `আপনার প্রোফাইলটি বর্তমানে পেন্ডিং রিভিউতে রাখা হয়েছে এবং অ্যাপের পাবলিক ডাক্তার লিস্ট থেকে সাময়িকভাবে লুকানো হয়েছে।`;

      await supabase.from("user_notifications").insert({
        id: `notif_doc_verify_${Date.now()}`,
        user_id: doc.user_id,
        title: notifTitle,
        body: notifBody,
        event_type: "doctor_verification_status",
        is_read: false,
      });

      setDoctors((prev) =>
        prev.map((d) =>
          d.user_id === doc.user_id
            ? {
                ...d,
                verification_status: newStatus,
                rejection_reason:
                  newStatus === "rejected" ? rejectionReason : null,
              }
            : d
        )
      );

      setSelectedDoctorForReview((prev) =>
        prev && prev.user_id === doc.user_id
          ? {
              ...prev,
              verification_status: newStatus,
              rejection_reason:
                newStatus === "rejected" ? rejectionReason : null,
            }
          : prev
      );

      if (newStatus === "verified") {
        showToast(
          `${doc.full_name} ভেরিফাইড হয়েছেন! এখন অ্যাপের Doctor List-এ তাঁকে দেখা যাবে।`,
          "success"
        );
      } else {
        showToast(
          `${doc.full_name}-এর স্ট্যাটাস '${newStatus.toUpperCase()}' করা হয়েছে (অ্যাপের Doctor List থেকে সরানো হয়েছে)।`,
          "info"
        );
      }
    } catch (err) {
      console.error("Failed to update doctor status:", err);
      showToast("ডাক্তারের স্ট্যাটাস আপডেট করতে সমস্যা হয়েছে।", "error");
    } finally {
      setActionBusy(null);
    }
  };

  const handleCreateDoctor = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newDocName.trim() || !newDocBmdc.trim()) {
      showToast("ডাক্তারের নাম এবং BMDC নম্বর আবশ্যক।", "error");
      return;
    }

    setActionBusy("create-doctor");
    try {
      const generatedId = `doc_web_${Date.now()}`;
      const formattedName = newDocName.trim().toLowerCase().startsWith("dr.")
        ? newDocName.trim()
        : `Dr. ${newDocName.trim()}`;

      const payload: DoctorProfile = {
        user_id: generatedId,
        full_name: formattedName,
        bmdc_number: newDocBmdc.trim(),
        specialty: newDocSpecialty.trim(),
        degrees: newDocDegrees.trim(),
        designation: newDocDesignation.trim(),
        experience_years: Number(newDocExperience) || 5,
        chamber_hospital: newDocHospital.trim(),
        chamber_area: newDocArea.trim(),
        chamber_room: newDocRoom.trim(),
        visiting_days: ["Sun", "Mon", "Tue", "Wed", "Thu"],
        visiting_start_time: "5:00 PM",
        visiting_end_time: "9:00 PM",
        new_patient_fee: Number(newDocNewFee) || 1000,
        follow_up_fee: Number(newDocFollowUpFee) || 600,
        verification_status: newDocInitialStatus,
        verification_docs: [
          "BMDC Registration Certificate.pdf",
          "National ID Verified.pdf",
        ],
        about_bio: `${formattedName} is a ${newDocSpecialty.trim()} specialist practicing at ${newDocHospital.trim()}, ${newDocArea.trim()}.`,
        rating: 4.9,
        reviews_count: 12,
      };

      const { error } = await supabase.from("doctor_profiles").insert({
        ...payload,
        updated_at: new Date().toISOString(),
      });

      if (error) throw error;

      setDoctors((prev) => [payload, ...prev]);
      setShowAddDoctorModal(false);
      showToast(
        newDocInitialStatus === "verified"
          ? `${formattedName} সরাসরি Verified হিসেবে যুক্ত হয়েছেন এবং অ্যাপের Doctor List-এ লাইভ আছেন!`
          : `${formattedName} Pending তালিকায় যুক্ত হয়েছেন। Verify বাটনে ক্লিক করলে অ্যাপে শো করবে।`,
        "success"
      );
    } catch (err) {
      console.error("Create doctor error:", err);
      showToast("নতুন ডাক্তার প্রোফাইল তৈরি করতে সমস্যা হয়েছে।", "error");
    } finally {
      setActionBusy(null);
    }
  };

  const handleDeleteDoctor = async (userId: string, name: string) => {
    setActionBusy(`del-doc-${userId}`);
    try {
      const { error } = await supabase
        .from("doctor_profiles")
        .delete()
        .eq("user_id", userId);
      if (error) throw error;
      setDoctors((prev) => prev.filter((d) => d.user_id !== userId));
      showToast(`${name}-এর প্রোফাইল মুছে ফেলা হয়েছে।`, "info");
    } catch (err) {
      console.error("Delete doctor error:", err);
      showToast("ডাক্তার প্রোফাইল মুছতে সমস্যা হয়েছে।", "error");
    } finally {
      setActionBusy(null);
    }
  };

  // ---------------------------------------------------------------------------
  // COMMUNITY POST PUBLISHING ACTIONS
  // ---------------------------------------------------------------------------
  const handlePublishCommunityPost = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!postTitle.trim() || !postExcerpt.trim()) {
      showToast(
        "পোস্টের শিরোনাম (Title) এবং সংক্ষিপ্ত সারসংক্ষেপ (Summary) দেওয়া আবশ্যক।",
        "error"
      );
      return;
    }

    setActionBusy("publish-post");
    try {
      const bullets = postSectionBullets
        .split("\n")
        .map((line) => line.trim())
        .filter((line) => line.length > 0);

      const newPost: CommunityPost = {
        id: `post_admin_${Date.now()}`,
        title: postTitle.trim(),
        excerpt: postExcerpt.trim(),
        topic: postTopic,
        topic_badge: postBadge.trim() || "Health Guide",
        author_id: "admin_editorial_board",
        author_name: postAuthorName.trim() || "Arunivo Medical Board",
        author_role: postAuthorRole.trim() || "Verified Editorial Desk",
        author_is_doctor: postAuthorIsDoctor,
        author_avatar: "",
        published_date: "Just now",
        reading_time_minutes: Number(postReadingMinutes) || 4,
        cover_image_asset: postCoverAsset,
        intro: postIntro.trim() || postExcerpt.trim(),
        sections: [
          {
            heading:
              postSectionHeading.trim() || "গুরুত্বপূর্ণ স্বাস্থ্য নির্দেশনা",
            body: postSectionBody.trim() || postExcerpt.trim(),
            bulletPoints: bullets.length > 0 ? bullets : undefined,
          },
        ],
        takeaway:
          postTakeaway.trim() ||
          "যেকোনো জটিল বা দীর্ঘস্থায়ী উপসর্গে অবহেলা না করে দ্রুত একজন নিবন্ধিত বিশেষজ্ঞ চিকিৎসকের পরামর্শ নিন।",
        like_count: 1,
        comments: [],
      };

      const { error } = await supabase.from("community_posts").insert({
        ...newPost,
        created_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
      });

      if (error) throw error;

      setPosts((prev) => [newPost, ...prev]);
      // Reset form fields
      setPostTitle("");
      setPostExcerpt("");
      setPostIntro("");
      setPostSectionBody("");
      setPostSectionBullets("");
      setPostTakeaway("");

      showToast(
        "কমিউনিটি হেলথ পোস্ট সফলভাবে পাবলিশ হয়েছে! এখন মোবাইল অ্যাপের Community ট্যাবে রিফ্রেশ করলেই পোস্টটি দেখা যাবে।",
        "success"
      );
    } catch (err) {
      console.error("Failed to publish community post:", err);
      showToast("কমিউনিটি পোস্ট পাবলিশ করতে সমস্যা হয়েছে।", "error");
    } finally {
      setActionBusy(null);
    }
  };

  const handleFillSamplePost = () => {
    setPostTitle(
      "ডেঙ্গু ও ভাইরাসজনিত জ্বরে প্লাটিলেট ও ফ্লুইড ম্যানেজমেন্ট: কখন হাসপাতালে যাবেন?"
    );
    setPostTopic("everydayWellness");
    setPostBadge("Internal Medicine");
    setPostAuthorName("Dr. Farhana Rahman");
    setPostAuthorRole("Senior Consultant, Internal Medicine (BMDC Verified)");
    setPostAuthorIsDoctor(true);
    setPostCoverAsset("assets/images/post_bp_habits.jpg");
    setPostReadingMinutes(4);
    setPostExcerpt(
      "জ্বর কমে যাওয়ার পরের ৪৮ ঘণ্টা ডেঙ্গু রোগীদের জন্য সবচেয়ে সংবেদনশীল সময়। বাসায় সঠিক তরল খাবার এবং বিপদচিহ্নগুলো চিনে রাখার পূর্ণাঙ্গ গাইড।"
    );
    setPostIntro(
      "অনেকেই মনে করেন ডেঙ্গু জ্বরে শরীরের তাপমাত্রা কমে গেলেই ঝুঁকি কেটে যায়। কিন্তু চিকিৎসা বিজ্ঞানের ভাষায় জ্বর ছাড়ার পরবর্তী ২৪ থেকে ৪৮ ঘণ্টাকে 'Critical Phase' বলা হয়, যখন প্লাজমা লিকেজ বা রক্তচাপ কমে যাওয়ার ঝুঁকি সবচেয়ে বেশি থাকে।"
    );
    setPostSectionHeading("বাসায় রোগীর যত্ন এবং জরুরি বিপদচিহ্নসমূহ");
    setPostSectionBody(
      "রোগীকে পর্যাপ্ত ওরস্যালাইন, ডাবের পানি, ফলের রস ও তরল খাবার দিন। চিকিৎসকের পরামর্শ ছাড়া কোনো ব্যথানাশক (NSAID যেমন Ibuprofen বা Aspirin) একদমই সেবন করাবেন না।"
    );
    setPostSectionBullets(
      "তীব্র পেটে ব্যথা বা ক্রমাগত বমি হওয়া\nমাড়ি, নাক বা মলের সাথে রক্তপাত দেখা দেওয়া\nঅতিরিক্ত দুর্বলতা, অস্থিরতা বা রক্তচাপ কমে যাওয়া\nহাত-পা ঠান্ডা হয়ে আসা বা ৬ ঘণ্টার বেশি প্রস্রাব না হওয়া"
    );
    setPostTakeaway(
      "জ্বর শুরুর ৩য় দিন থেকে চিকিৎসকের পরামর্শে CBC ও Hematocrit (HCT) পরীক্ষা করুন এবং প্লাটিলেট কমে যাওয়ার পাশাপাশি HCT বাড়ছে কি না সেদিকে বিশেষ নজর রাখুন।"
    );
  };

  const handleDeletePost = async (id: string, title: string) => {
    setActionBusy(`del-post-${id}`);
    try {
      const { error } = await supabase
        .from("community_posts")
        .delete()
        .eq("id", id);
      if (error) throw error;
      setPosts((prev) => prev.filter((p) => p.id !== id));
      showToast(`"${title.slice(0, 32)}..." পোস্টটি মুছে ফেলা হয়েছে।`, "info");
    } catch (err) {
      console.error("Failed to delete post:", err);
      showToast("পোস্ট মুছতে সমস্যা হয়েছে।", "error");
    } finally {
      setActionBusy(null);
    }
  };

  // ---------------------------------------------------------------------------
  // BLOOD & ANTI-SCAM MODERATION ACTIONS
  // ---------------------------------------------------------------------------
  const handleBloodRequestStatus = async (id: string, status: string) => {
    setActionBusy(`blood-${id}`);
    try {
      const { error } = await supabase
        .from("blood_requests")
        .update({ status })
        .eq("id", id);
      if (error) throw error;
      setBloodRequests((prev) =>
        prev.map((r) => (r.id === id ? { ...r, status } : r))
      );
      showToast(`রক্তের আবেদনের স্ট্যাটাস '${status}' করা হয়েছে।`, "success");
    } catch (err) {
      console.error("Blood status update error:", err);
      showToast("স্ট্যাটাস আপডেট করতে সমস্যা হয়েছে।", "error");
    } finally {
      setActionBusy(null);
    }
  };

  // ---------------------------------------------------------------------------
  // COMPUTED METRICS & FILTERS
  // ---------------------------------------------------------------------------
  const pendingDoctorsCount = doctors.filter(
    (d) => d.verification_status === "pending"
  ).length;
  const verifiedDoctorsCount = doctors.filter(
    (d) => d.verification_status === "verified"
  ).length;
  const activeBloodCount = bloodRequests.filter(
    (r) => r.status === "active"
  ).length;
  const flaggedOffersCount = donationOffers.filter(
    (o) => o.is_flagged_fraud
  ).length;

  const filteredDoctors = doctors.filter((doc) => {
    const matchesStatus =
      doctorFilter === "all"
        ? true
        : doctorFilter === "pending"
        ? doc.verification_status === "pending"
        : doctorFilter === "verified"
        ? doc.verification_status === "verified"
        : doc.verification_status === "unverified" ||
          doc.verification_status === "rejected";

    const q = doctorSearch.trim().toLowerCase();
    const matchesQuery =
      !q ||
      doc.full_name.toLowerCase().includes(q) ||
      (doc.bmdc_number || "").toLowerCase().includes(q) ||
      (doc.specialty || "").toLowerCase().includes(q) ||
      (doc.chamber_hospital || "").toLowerCase().includes(q);

    return matchesStatus && matchesQuery;
  });

  return (
    <div className="min-h-screen flex flex-col bg-slate-50">
      {/* Top Navbar */}
      <header className="sticky top-0 z-30 bg-slate-900 text-white border-b border-slate-800 shadow-sm">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-sky-500 to-teal-500 flex items-center justify-center shadow-md">
              <ShieldCheck className="w-6 h-6 text-white" />
            </div>
            <div>
              <div className="flex items-center gap-2">
                <h1 className="font-bold text-lg tracking-tight">
                  Arunivo Admin Control Center
                </h1>
                <span className="px-2 py-0.5 text-[11px] font-semibold uppercase tracking-wider bg-emerald-500/20 text-emerald-300 border border-emerald-500/30 rounded-full">
                  Live Supabase DB
                </span>
              </div>
              <p className="text-xs text-slate-400 hidden sm:block">
                Direct Web Access (No Password Gate) • Connected to{" "}
                <span className="font-mono text-slate-300">{SUPABASE_URL}</span>
              </p>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <button
              onClick={fetchAllData}
              disabled={loading}
              className="inline-flex items-center gap-2 px-3.5 py-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-100 text-xs font-medium border border-slate-700 transition"
            >
              <RefreshCw
                className={`w-3.5 h-3.5 ${loading ? "animate-spin" : ""}`}
              />
              <span>{loading ? "Syncing..." : "Sync Live Data"}</span>
            </button>
          </div>
        </div>
      </header>

      {/* Toast Banner */}
      {toastMessage && (
        <div className="fixed bottom-5 right-5 z-50 max-w-md animate-in fade-in slide-in-from-bottom-3">
          <div
            className={`px-4 py-3 rounded-xl shadow-lg border flex items-start gap-3 ${
              toastMessage.type === "success"
                ? "bg-emerald-950 text-emerald-100 border-emerald-700"
                : toastMessage.type === "error"
                ? "bg-rose-950 text-rose-100 border-rose-700"
                : "bg-slate-900 text-slate-100 border-slate-700"
            }`}
          >
            <CheckCircle2 className="w-5 h-5 shrink-0 mt-0.5 text-emerald-400" />
            <div className="text-sm font-medium leading-snug">
              {toastMessage.text}
            </div>
          </div>
        </div>
      )}

      {/* Navigation Tabs */}
      <div className="bg-white border-b border-slate-200">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <nav className="flex space-x-1 overflow-x-auto py-2">
            <button
              onClick={() => setActiveTab("doctors")}
              className={`flex items-center gap-2 px-4 py-2.5 rounded-lg text-sm font-semibold whitespace-nowrap transition ${
                activeTab === "doctors"
                  ? "bg-sky-50 text-sky-700 border border-sky-200"
                  : "text-slate-600 hover:bg-slate-100"
              }`}
            >
              <UserCheck className="w-4 h-4" />
              <span>Doctor Verification & Directory</span>
              {pendingDoctorsCount > 0 && (
                <span className="px-2 py-0.5 text-xs rounded-full bg-amber-500 text-white font-bold">
                  {pendingDoctorsCount} Pending
                </span>
              )}
            </button>

            <button
              onClick={() => setActiveTab("community")}
              className={`flex items-center gap-2 px-4 py-2.5 rounded-lg text-sm font-semibold whitespace-nowrap transition ${
                activeTab === "community"
                  ? "bg-sky-50 text-sky-700 border border-sky-200"
                  : "text-slate-600 hover:bg-slate-100"
              }`}
            >
              <BookOpen className="w-4 h-4" />
              <span>Community Health Post Publisher</span>
              <span className="px-2 py-0.5 text-xs rounded-full bg-slate-100 text-slate-700 font-semibold">
                {posts.length}
              </span>
            </button>

            <button
              onClick={() => setActiveTab("overview")}
              className={`flex items-center gap-2 px-4 py-2.5 rounded-lg text-sm font-semibold whitespace-nowrap transition ${
                activeTab === "overview"
                  ? "bg-sky-50 text-sky-700 border border-sky-200"
                  : "text-slate-600 hover:bg-slate-100"
              }`}
            >
              <Activity className="w-4 h-4" />
              <span>System Overview</span>
            </button>

            <button
              onClick={() => setActiveTab("blood")}
              className={`flex items-center gap-2 px-4 py-2.5 rounded-lg text-sm font-semibold whitespace-nowrap transition ${
                activeTab === "blood"
                  ? "bg-sky-50 text-sky-700 border border-sky-200"
                  : "text-slate-600 hover:bg-slate-100"
              }`}
            >
              <Droplets className="w-4 h-4" />
              <span>Blood & Anti-Scam Moderation</span>
              {flaggedOffersCount > 0 && (
                <span className="px-2 py-0.5 text-xs rounded-full bg-rose-600 text-white font-bold">
                  {flaggedOffersCount} Fraud Flag
                </span>
              )}
            </button>

            <button
              onClick={() => setActiveTab("appointments")}
              className={`flex items-center gap-2 px-4 py-2.5 rounded-lg text-sm font-semibold whitespace-nowrap transition ${
                activeTab === "appointments"
                  ? "bg-sky-50 text-sky-700 border border-sky-200"
                  : "text-slate-600 hover:bg-slate-100"
              }`}
            >
              <Calendar className="w-4 h-4" />
              <span>Appointments Monitor</span>
              <span className="px-2 py-0.5 text-xs rounded-full bg-slate-100 text-slate-700 font-semibold">
                {appointments.length}
              </span>
            </button>
          </nav>
        </div>
      </div>

      {/* Main Content Area */}
      <main className="flex-1 max-w-7xl w-full mx-auto px-4 sm:px-6 lg:px-8 py-6 space-y-6">
        {/* KPI Summary Strip */}
        <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-6 gap-3">
          <div
            onClick={() => {
              setActiveTab("doctors");
              setDoctorFilter("pending");
            }}
            className="cursor-pointer bg-white p-4 rounded-xl border border-amber-200 shadow-sm hover:border-amber-400 transition"
          >
            <div className="flex items-center justify-between text-amber-600 mb-1">
              <span className="text-xs font-semibold uppercase">
                Pending Doctors
              </span>
              <Clock className="w-4 h-4" />
            </div>
            <div className="text-2xl font-extrabold text-slate-900">
              {pendingDoctorsCount}
            </div>
            <p className="text-[11px] text-slate-500 mt-0.5">
              Awaiting BMDC approval
            </p>
          </div>

          <div
            onClick={() => {
              setActiveTab("doctors");
              setDoctorFilter("verified");
            }}
            className="cursor-pointer bg-white p-4 rounded-xl border border-emerald-200 shadow-sm hover:border-emerald-400 transition"
          >
            <div className="flex items-center justify-between text-emerald-600 mb-1">
              <span className="text-xs font-semibold uppercase">
                Verified Doctors
              </span>
              <UserCheck className="w-4 h-4" />
            </div>
            <div className="text-2xl font-extrabold text-slate-900">
              {verifiedDoctorsCount}
            </div>
            <p className="text-[11px] text-slate-500 mt-0.5">
              Live in Mobile App List
            </p>
          </div>

          <div
            onClick={() => setActiveTab("community")}
            className="cursor-pointer bg-white p-4 rounded-xl border border-sky-200 shadow-sm hover:border-sky-400 transition"
          >
            <div className="flex items-center justify-between text-sky-600 mb-1">
              <span className="text-xs font-semibold uppercase">
                Community Posts
              </span>
              <FileText className="w-4 h-4" />
            </div>
            <div className="text-2xl font-extrabold text-slate-900">
              {posts.length}
            </div>
            <p className="text-[11px] text-slate-500 mt-0.5">
              Live in App Feed
            </p>
          </div>

          <div
            onClick={() => setActiveTab("blood")}
            className="cursor-pointer bg-white p-4 rounded-xl border border-rose-200 shadow-sm hover:border-rose-400 transition"
          >
            <div className="flex items-center justify-between text-rose-600 mb-1">
              <span className="text-xs font-semibold uppercase">
                Active Blood Req
              </span>
              <Droplets className="w-4 h-4" />
            </div>
            <div className="text-2xl font-extrabold text-slate-900">
              {activeBloodCount}
            </div>
            <p className="text-[11px] text-slate-500 mt-0.5">
              Total {bloodRequests.length} requests
            </p>
          </div>

          <div
            onClick={() => setActiveTab("blood")}
            className="cursor-pointer bg-white p-4 rounded-xl border border-slate-200 shadow-sm hover:border-slate-400 transition"
          >
            <div className="flex items-center justify-between text-purple-600 mb-1">
              <span className="text-xs font-semibold uppercase">
                Fraud Flagged
              </span>
              <AlertTriangle className="w-4 h-4" />
            </div>
            <div className="text-2xl font-extrabold text-slate-900">
              {flaggedOffersCount}
            </div>
            <p className="text-[11px] text-slate-500 mt-0.5">
              Money/Scam donor reports
            </p>
          </div>

          <div
            onClick={() => setActiveTab("appointments")}
            className="cursor-pointer bg-white p-4 rounded-xl border border-slate-200 shadow-sm hover:border-slate-400 transition"
          >
            <div className="flex items-center justify-between text-indigo-600 mb-1">
              <span className="text-xs font-semibold uppercase">
                Appointments
              </span>
              <Calendar className="w-4 h-4" />
            </div>
            <div className="text-2xl font-extrabold text-slate-900">
              {appointments.length}
            </div>
            <p className="text-[11px] text-slate-500 mt-0.5">
              Chamber bookings
            </p>
          </div>
        </div>

        {/* ===================================================================
            TAB 1: DOCTOR VERIFICATION & DIRECTORY
        =================================================================== */}
        {activeTab === "doctors" && (
          <div className="space-y-5">
            {/* Workflow Explanation Banner */}
            <div className="bg-gradient-to-r from-sky-900 via-slate-900 to-teal-950 text-white rounded-2xl p-5 shadow-sm border border-sky-800/40 flex flex-col md:flex-row md:items-center justify-between gap-4">
              <div className="space-y-1.5 max-w-3xl">
                <div className="inline-flex items-center gap-2 px-2.5 py-1 rounded-full bg-sky-500/20 text-sky-300 text-xs font-semibold">
                  <Stethoscope className="w-3.5 h-3.5" />
                  <span>End-to-End Mobile App Doctor Verification Flow</span>
                </div>
                <h2 className="text-lg font-bold">
                  ডাক্তার ভেরিফিকেশন কন্ট্রোল প্যানেল (BMDC Gatekeeper)
                </h2>
                <p className="text-xs sm:text-sm text-slate-300 leading-relaxed">
                  মোবাইল অ্যাপে কোনো ডাক্তার রেজিস্ট্রেশন বা BMDC ভেরিফিকেশন সাবমিট
                  করলে তাঁর স্ট্যাটাস থাকে{" "}
                  <span className="text-amber-300 font-semibold">PENDING</span>।
                  যতক্ষণ না আপনি এখান থেকে{" "}
                  <span className="text-emerald-300 font-semibold">
                    &ldquo;Verify &amp; Show in App&rdquo;
                  </span>{" "}
                  বাটনে ক্লিক করছেন, ততক্ষণ তাঁকে মোবাইল অ্যাপের{" "}
                  <span className="underline">Doctor List (Find Specialists)</span>
                  -এ দেখানো হবে না। ভেরিফাই করার সাথে সাথেই তিনি অ্যাপে যুক্ত হবেন!
                </p>
              </div>
              <div className="shrink-0">
                <button
                  onClick={() => setShowAddDoctorModal(true)}
                  className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-sky-500 hover:bg-sky-400 text-slate-950 font-bold text-sm shadow transition"
                >
                  <Plus className="w-4 h-4" />
                  <span>Add / Register Test Doctor</span>
                </button>
              </div>
            </div>

            {/* Filter & Search Bar */}
            <div className="bg-white p-4 rounded-xl border border-slate-200 shadow-sm flex flex-col md:flex-row gap-3 items-stretch md:items-center justify-between">
              <div className="flex flex-wrap gap-2">
                <button
                  onClick={() => setDoctorFilter("all")}
                  className={`px-3.5 py-1.5 rounded-lg text-xs font-semibold transition ${
                    doctorFilter === "all"
                      ? "bg-slate-900 text-white"
                      : "bg-slate-100 text-slate-600 hover:bg-slate-200"
                  }`}
                >
                  All Doctors ({doctors.length})
                </button>
                <button
                  onClick={() => setDoctorFilter("pending")}
                  className={`px-3.5 py-1.5 rounded-lg text-xs font-semibold transition ${
                    doctorFilter === "pending"
                      ? "bg-amber-500 text-white"
                      : "bg-amber-50 text-amber-800 hover:bg-amber-100 border border-amber-200"
                  }`}
                >
                  ⏳ Pending Verification ({pendingDoctorsCount})
                </button>
                <button
                  onClick={() => setDoctorFilter("verified")}
                  className={`px-3.5 py-1.5 rounded-lg text-xs font-semibold transition ${
                    doctorFilter === "verified"
                      ? "bg-emerald-600 text-white"
                      : "bg-emerald-50 text-emerald-800 hover:bg-emerald-100 border border-emerald-200"
                  }`}
                >
                  ✅ Verified & Live in App ({verifiedDoctorsCount})
                </button>
                <button
                  onClick={() => setDoctorFilter("other")}
                  className={`px-3.5 py-1.5 rounded-lg text-xs font-semibold transition ${
                    doctorFilter === "other"
                      ? "bg-rose-600 text-white"
                      : "bg-rose-50 text-rose-800 hover:bg-rose-100 border border-rose-200"
                  }`}
                >
                  Unverified / Rejected (
                  {
                    doctors.filter(
                      (d) =>
                        d.verification_status === "unverified" ||
                        d.verification_status === "rejected"
                    ).length
                  }
                  )
                </button>
              </div>

              <div className="relative flex-1 max-w-md">
                <Search className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  value={doctorSearch}
                  onChange={(e) => setDoctorSearch(e.target.value)}
                  placeholder="Search doctor name, BMDC reg no, specialty, hospital..."
                  className="w-full pl-9 pr-3 py-2 text-sm rounded-lg border border-slate-200 focus:outline-none focus:ring-2 focus:ring-sky-500"
                />
              </div>
            </div>

            {/* Doctors List */}
            {filteredDoctors.length === 0 ? (
              <div className="bg-white rounded-2xl border border-slate-200 p-12 text-center space-y-3">
                <Stethoscope className="w-10 h-10 text-slate-400 mx-auto" />
                <h3 className="text-base font-bold text-slate-800">
                  এই ফিল্টারে কোনো ডাক্তার প্রোফাইল পাওয়া যায়নি
                </h3>
                <p className="text-xs text-slate-500 max-w-md mx-auto">
                  মোবাইল অ্যাপে ডাক্তার হিসেবে সাইন-আপ করলে অথবা উপরের &ldquo;Add /
                  Register Test Doctor&rdquo; বাটনে ক্লিক করলে এখানে ডাক্তারের প্রোফাইল
                  দেখা যাবে।
                </p>
              </div>
            ) : (
              <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
                {filteredDoctors.map((doc) => {
                  const isVerified = doc.verification_status === "verified";
                  const isPending = doc.verification_status === "pending";
                  const isRejected = doc.verification_status === "rejected";
                  const isBusy = actionBusy === `doc-${doc.user_id}`;
                  const parsedDocs = parseVerificationDocs(
                    doc.verification_docs
                  );

                  return (
                    <div
                      key={doc.user_id}
                      className={`bg-white rounded-2xl border p-5 shadow-sm transition flex flex-col justify-between gap-4 ${
                        isVerified
                          ? "border-emerald-200"
                          : isPending
                          ? "border-amber-300 ring-1 ring-amber-200"
                          : isRejected
                          ? "border-rose-200"
                          : "border-slate-200"
                      }`}
                    >
                      <div className="space-y-3.5">
                        {/* Header Row with Clickable Portrait */}
                        <div className="flex items-start justify-between gap-3">
                          <div className="flex items-center gap-3">
                            {doc.avatar_url &&
                            doc.avatar_url.startsWith("http") ? (
                              <button
                                type="button"
                                onClick={() =>
                                  openLightbox(
                                    `${doc.full_name} — Portrait Photo`,
                                    doc.avatar_url!
                                  )
                                }
                                className="relative group shrink-0"
                                title="Click to zoom doctor photo"
                              >
                                <img
                                  src={doc.avatar_url}
                                  alt={doc.full_name}
                                  className="w-14 h-14 rounded-full object-cover border-2 border-sky-300 shadow-sm group-hover:opacity-90 transition"
                                />
                                <span className="absolute inset-0 rounded-full bg-slate-900/40 opacity-0 group-hover:opacity-100 flex items-center justify-center transition">
                                  <ZoomIn className="w-4 h-4 text-white" />
                                </span>
                              </button>
                            ) : (
                              <div className="w-14 h-14 rounded-full bg-sky-100 text-sky-700 font-bold text-base flex items-center justify-center border border-sky-200 shrink-0">
                                {doc.full_name
                                  .replace(/^Dr\.\s*/i, "")
                                  .split(" ")
                                  .map((p) => p[0] || "")
                                  .slice(0, 2)
                                  .join("")
                                  .toUpperCase() || "DR"}
                              </div>
                            )}
                            <div>
                              <div className="flex items-center gap-2 flex-wrap">
                                <h3 className="text-base font-bold text-slate-900">
                                  {doc.full_name}
                                </h3>
                                <span className="px-2.5 py-0.5 rounded-full text-xs font-semibold bg-sky-50 text-sky-700 border border-sky-200">
                                  {doc.specialty || "General Medicine"}
                                </span>
                              </div>
                              <p className="text-xs text-slate-600 mt-0.5 font-medium">
                                {doc.degrees || "MBBS"} •{" "}
                                {doc.designation || "Consultant Physician"}
                              </p>
                              {(doc.email || doc.phone) && (
                                <div className="flex flex-wrap items-center gap-x-3 gap-y-0.5 mt-1 text-[11px] text-slate-500">
                                  {doc.email && (
                                    <span className="inline-flex items-center gap-1">
                                      <Mail className="w-3 h-3 text-slate-400" />
                                      {doc.email}
                                    </span>
                                  )}
                                  {doc.phone && (
                                    <span className="inline-flex items-center gap-1 font-mono">
                                      <Phone className="w-3 h-3 text-slate-400" />
                                      {doc.phone}
                                    </span>
                                  )}
                                </div>
                              )}
                            </div>
                          </div>

                          {/* Status Badge */}
                          <div className="shrink-0">
                            {isVerified ? (
                              <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold bg-emerald-100 text-emerald-800 border border-emerald-300">
                                <CheckCircle2 className="w-3.5 h-3.5 text-emerald-600" />
                                LIVE IN APP
                              </span>
                            ) : isPending ? (
                              <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold bg-amber-100 text-amber-800 border border-amber-300">
                                <Clock className="w-3.5 h-3.5 text-amber-600" />
                                PENDING REVIEW
                              </span>
                            ) : isRejected ? (
                              <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold bg-rose-100 text-rose-800 border border-rose-300">
                                <XCircle className="w-3.5 h-3.5 text-rose-600" />
                                REJECTED
                              </span>
                            ) : (
                              <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold bg-slate-100 text-slate-700 border border-slate-300">
                                UNVERIFIED
                              </span>
                            )}
                          </div>
                        </div>

                        {/* Complete Verification Credentials Grid */}
                        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5 bg-slate-50 p-3.5 rounded-xl border border-slate-200/70 text-xs">
                          <div className="flex items-start gap-2">
                            <Award className="w-4 h-4 text-sky-600 shrink-0 mt-0.5" />
                            <div>
                              <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                                BMDC Reg Number
                              </span>
                              <div className="flex items-center gap-2 flex-wrap">
                                <span className="font-mono font-extrabold text-slate-900">
                                  {doc.bmdc_number
                                    ? doc.bmdc_number
                                    : "Not Submitted Yet"}
                                </span>
                                {doc.bmdc_number && (
                                  <a
                                    href="https://verify.bmdc.org.bd/"
                                    target="_blank"
                                    rel="noopener noreferrer"
                                    className="inline-flex items-center gap-0.5 text-[10px] font-bold text-sky-600 hover:underline"
                                  >
                                    BMDC Check
                                    <ExternalLink className="w-2.5 h-2.5" />
                                  </a>
                                )}
                              </div>
                            </div>
                          </div>

                          <div className="flex items-start gap-2">
                            <GraduationCap className="w-4 h-4 text-indigo-600 shrink-0 mt-0.5" />
                            <div>
                              <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                                Medical College / Institution
                              </span>
                              <span className="font-semibold text-slate-800">
                                {doc.medical_institution || "Not Submitted"}
                              </span>
                            </div>
                          </div>

                          <div className="flex items-start gap-2">
                            <Building2 className="w-4 h-4 text-teal-600 shrink-0 mt-0.5" />
                            <div>
                              <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                                Workplace / Chamber
                              </span>
                              <span className="font-semibold text-slate-800">
                                {doc.chamber_hospital || "Not Set"} (
                                {doc.chamber_area || "Dhaka"})
                              </span>
                            </div>
                          </div>

                          <div className="flex items-start gap-2">
                            <Video className="w-4 h-4 text-emerald-600 shrink-0 mt-0.5" />
                            <div>
                              <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                                Consultation Mode &amp; Fees
                              </span>
                              <span className="font-semibold text-slate-800">
                                {doc.consultation_mode ||
                                  "Online Video Consultation"}{" "}
                                • ৳{doc.new_patient_fee ?? 500} / ৳
                                {doc.follow_up_fee ?? 300}
                              </span>
                            </div>
                          </div>

                          <div>
                            <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                              Visiting Schedule
                            </span>
                            <span className="font-semibold text-slate-800">
                              {Array.isArray(doc.visiting_days)
                                ? doc.visiting_days.join(", ")
                                : doc.visiting_days || "Sun - Thu"}{" "}
                              • {doc.visiting_start_time || "5:00 PM"} -{" "}
                              {doc.visiting_end_time || "9:00 PM"}
                            </span>
                          </div>

                          <div>
                            <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                              Submitted For Review
                            </span>
                            <span className="font-semibold text-slate-800">
                              {formatDateTime(doc.verification_submitted_at)}
                            </span>
                          </div>
                        </div>

                        {/* Rejection Note if rejected */}
                        {isRejected && doc.rejection_reason && (
                          <div className="p-2.5 rounded-xl bg-rose-50 border border-rose-200 text-xs text-rose-800">
                            <span className="font-bold">Rejection Reason: </span>
                            {doc.rejection_reason}
                          </div>
                        )}

                        {/* Inline Visual Certificate Thumbnails */}
                        <div className="space-y-2">
                          <div className="flex items-center justify-between">
                            <span className="text-[11px] font-bold uppercase tracking-wide text-slate-500 flex items-center gap-1.5">
                              <FileCheck2 className="w-3.5 h-3.5 text-sky-600" />
                              Submitted Certificates ({parsedDocs.length})
                            </span>
                            <button
                              type="button"
                              onClick={() => openDoctorReviewModal(doc)}
                              className="text-xs font-bold text-sky-600 hover:text-sky-700 hover:underline inline-flex items-center gap-1"
                            >
                              <ClipboardCheck className="w-3.5 h-3.5" />
                              <span>Inspect Full Dossier</span>
                            </button>
                          </div>

                          {parsedDocs.length === 0 ? (
                            <div className="p-3 rounded-xl bg-slate-50 border border-dashed border-slate-200 text-xs text-slate-400 text-center">
                              কোনো সার্টিফিকেট এখনো আপলোড করা হয়নি
                            </div>
                          ) : (
                            <div className="grid grid-cols-3 gap-2">
                              {parsedDocs.map((cert, idx) => (
                                <div
                                  key={idx}
                                  className="group relative rounded-xl border border-slate-200 overflow-hidden bg-slate-100 hover:border-sky-400 transition"
                                >
                                  {cert.url && cert.isImage ? (
                                    <button
                                      type="button"
                                      onClick={() =>
                                        openLightbox(
                                          `${doc.full_name} — ${cert.label}`,
                                          cert.url!
                                        )
                                      }
                                      className="block w-full text-left"
                                    >
                                      <div className="relative h-24 w-full bg-slate-200 overflow-hidden">
                                        <img
                                          src={cert.url}
                                          alt={cert.label}
                                          className="w-full h-full object-cover group-hover:scale-105 transition duration-200"
                                        />
                                        <div className="absolute inset-0 bg-slate-900/35 opacity-0 group-hover:opacity-100 flex items-center justify-center transition">
                                          <span className="px-2 py-1 rounded-md bg-white/95 text-slate-900 text-[10px] font-bold inline-flex items-center gap-1 shadow">
                                            <ZoomIn className="w-3 h-3" />
                                            Zoom
                                          </span>
                                        </div>
                                      </div>
                                      <div className="px-2 py-1.5 bg-white text-[10.5px] font-bold text-slate-800 truncate border-t border-slate-100">
                                        {cert.label}
                                      </div>
                                    </button>
                                  ) : cert.url ? (
                                    <a
                                      href={cert.url}
                                      target="_blank"
                                      rel="noopener noreferrer"
                                      className="flex flex-col items-center justify-center h-28 p-2 text-center hover:bg-sky-50 transition"
                                    >
                                      <FileText className="w-6 h-6 text-sky-600 mb-1" />
                                      <span className="text-[10.5px] font-bold text-slate-800 line-clamp-2">
                                        {cert.label}
                                      </span>
                                    </a>
                                  ) : (
                                    <div className="flex flex-col items-center justify-center h-24 p-2 text-center">
                                      <FileText className="w-5 h-5 text-slate-400 mb-1" />
                                      <span className="text-[10px] font-medium text-slate-600 line-clamp-2">
                                        {cert.label}
                                      </span>
                                    </div>
                                  )}
                                </div>
                              ))}
                            </div>
                          )}
                        </div>
                      </div>

                      {/* Action Buttons Footer */}
                      <div className="pt-3 border-t border-slate-100 flex flex-wrap items-center justify-between gap-2">
                        <div className="flex flex-wrap items-center gap-2">
                          <button
                            type="button"
                            onClick={() => openDoctorReviewModal(doc)}
                            className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-sky-50 hover:bg-sky-100 text-sky-800 border border-sky-200 text-xs font-bold transition"
                          >
                            <Eye className="w-3.5 h-3.5" />
                            <span>Inspect &amp; Review</span>
                          </button>

                          {!isVerified ? (
                            <button
                              disabled={isBusy}
                              onClick={() =>
                                handleDoctorStatusChange(doc, "verified")
                              }
                              className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-bold shadow-sm transition disabled:opacity-50"
                            >
                              <CheckCircle2 className="w-4 h-4" />
                              <span>Verify &amp; Show in App</span>
                            </button>
                          ) : (
                            <button
                              disabled={isBusy}
                              onClick={() =>
                                handleDoctorStatusChange(doc, "pending")
                              }
                              className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-amber-500 hover:bg-amber-600 text-white text-xs font-bold shadow-sm transition disabled:opacity-50"
                            >
                              <Clock className="w-4 h-4" />
                              <span>Unverify (Hide from App)</span>
                            </button>
                          )}

                          {!isRejected && (
                            <button
                              disabled={isBusy}
                              onClick={() =>
                                handleDoctorStatusChange(doc, "rejected")
                              }
                              className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-rose-50 hover:bg-rose-100 text-rose-700 border border-rose-200 text-xs font-semibold transition disabled:opacity-50"
                            >
                              <XCircle className="w-3.5 h-3.5" />
                              <span>Reject</span>
                            </button>
                          )}
                        </div>

                        <button
                          onClick={() =>
                            handleDeleteDoctor(doc.user_id, doc.full_name)
                          }
                          disabled={actionBusy === `del-doc-${doc.user_id}`}
                          className="p-2 rounded-lg text-slate-400 hover:text-rose-600 hover:bg-rose-50 transition"
                          title="Delete Doctor Profile"
                        >
                          <Trash2 className="w-4 h-4" />
                        </button>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        )}

        {/* ===================================================================
            TAB 2: COMMUNITY HEALTH POST PUBLISHER
        =================================================================== */}
        {activeTab === "community" && (
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
            {/* Left Column: Composer Form (7 cols) */}
            <div className="lg:col-span-7 bg-white rounded-2xl border border-slate-200 shadow-sm p-6 space-y-5">
              <div className="flex items-center justify-between border-b border-slate-100 pb-4">
                <div>
                  <span className="text-xs font-bold uppercase tracking-wider text-sky-600">
                    Mobile App Community Feed Publisher
                  </span>
                  <h2 className="text-lg font-bold text-slate-900 mt-0.5">
                    নতুন কমিউনিটি হেলথ আর্টিকেল পোস্ট করুন
                  </h2>
                </div>
                <button
                  type="button"
                  onClick={handleFillSamplePost}
                  className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-sky-50 hover:bg-sky-100 text-sky-700 border border-sky-200 text-xs font-semibold transition"
                >
                  <Sparkles className="w-3.5 h-3.5" />
                  <span>Auto-Fill Sample Post</span>
                </button>
              </div>

              <form onSubmit={handlePublishCommunityPost} className="space-y-4">
                <div>
                  <label className="block text-xs font-bold text-slate-700 mb-1">
                    Article Title (শিরোনাম) *
                  </label>
                  <input
                    type="text"
                    required
                    value={postTitle}
                    onChange={(e) => setPostTitle(e.target.value)}
                    placeholder="যেমন: ডেঙ্গু জ্বরে প্লাটিলেট ও ফ্লুইড ম্যানেজমেন্ট: কখন হাসপাতালে যাবেন?"
                    className="w-full px-3.5 py-2.5 text-sm rounded-xl border border-slate-200 focus:outline-none focus:ring-2 focus:ring-sky-500"
                  />
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <div>
                    <label className="block text-xs font-bold text-slate-700 mb-1">
                      Category Topic (ক্যাটাগরি ট্যাব)
                    </label>
                    <select
                      value={postTopic}
                      onChange={(e) => {
                        setPostTopic(e.target.value);
                        const match = TOPIC_OPTIONS.find(
                          (t) => t.value === e.target.value
                        );
                        if (match) setPostBadge(match.defaultBadge);
                      }}
                      className="w-full px-3 py-2.5 text-sm rounded-xl border border-slate-200 bg-white focus:outline-none focus:ring-2 focus:ring-sky-500"
                    >
                      {TOPIC_OPTIONS.map((t) => (
                        <option key={t.value} value={t.value}>
                          {t.label}
                        </option>
                      ))}
                    </select>
                  </div>

                  <div>
                    <label className="block text-xs font-bold text-slate-700 mb-1">
                      Specialty Badge (যেমন: Cardiology / Donor Health)
                    </label>
                    <input
                      type="text"
                      value={postBadge}
                      onChange={(e) => setPostBadge(e.target.value)}
                      placeholder="Internal Medicine"
                      className="w-full px-3.5 py-2.5 text-sm rounded-xl border border-slate-200 focus:outline-none focus:ring-2 focus:ring-sky-500"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <div>
                    <label className="block text-xs font-bold text-slate-700 mb-1">
                      Author Name (লেখক / ডাক্তারের নাম)
                    </label>
                    <input
                      type="text"
                      value={postAuthorName}
                      onChange={(e) => setPostAuthorName(e.target.value)}
                      className="w-full px-3.5 py-2 text-sm rounded-xl border border-slate-200"
                    />
                  </div>

                  <div>
                    <label className="block text-xs font-bold text-slate-700 mb-1">
                      Author Role / Designation
                    </label>
                    <input
                      type="text"
                      value={postAuthorRole}
                      onChange={(e) => setPostAuthorRole(e.target.value)}
                      className="w-full px-3.5 py-2 text-sm rounded-xl border border-slate-200"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 items-center">
                  <div className="sm:col-span-2">
                    <label className="block text-xs font-bold text-slate-700 mb-1">
                      App Cover Image Preset
                    </label>
                    <select
                      value={postCoverAsset}
                      onChange={(e) => setPostCoverAsset(e.target.value)}
                      className="w-full px-3 py-2 text-sm rounded-xl border border-slate-200 bg-white"
                    >
                      {COVER_PRESETS.map((c) => (
                        <option key={c.value} value={c.value}>
                          {c.label}
                        </option>
                      ))}
                    </select>
                  </div>

                  <div>
                    <label className="block text-xs font-bold text-slate-700 mb-1">
                      Read Time (Min)
                    </label>
                    <input
                      type="number"
                      min={1}
                      max={30}
                      value={postReadingMinutes}
                      onChange={(e) =>
                        setPostReadingMinutes(Number(e.target.value))
                      }
                      className="w-full px-3.5 py-2 text-sm rounded-xl border border-slate-200"
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-xs font-bold text-slate-700 mb-1">
                    Short Summary / Feed Excerpt (ফিডে যে সংক্ষিপ্ত বিবরণ দেখাবে) *
                  </label>
                  <textarea
                    rows={2}
                    required
                    value={postExcerpt}
                    onChange={(e) => setPostExcerpt(e.target.value)}
                    placeholder=" ২-৩ লাইনের মূল সারসংক্ষেপ যা কমিউনিটি ফিড কার্ডে দেখাবে..."
                    className="w-full px-3.5 py-2 text-sm rounded-xl border border-slate-200 focus:outline-none focus:ring-2 focus:ring-sky-500"
                  />
                </div>

                <div>
                  <label className="block text-xs font-bold text-slate-700 mb-1">
                    Introduction Paragraph (ভূমিকা অনুচ্ছেদ)
                  </label>
                  <textarea
                    rows={3}
                    value={postIntro}
                    onChange={(e) => setPostIntro(e.target.value)}
                    placeholder="আর্টিকেলের বিস্তারিত ভূমিকা..."
                    className="w-full px-3.5 py-2 text-sm rounded-xl border border-slate-200 focus:outline-none focus:ring-2 focus:ring-sky-500"
                  />
                </div>

                <div className="p-4 rounded-xl bg-slate-50 border border-slate-200 space-y-3">
                  <div className="text-xs font-bold text-slate-800 uppercase">
                    Article Main Section &amp; Checklists
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-slate-600 mb-1">
                      Section Heading (সেকশন শিরোনাম)
                    </label>
                    <input
                      type="text"
                      value={postSectionHeading}
                      onChange={(e) => setPostSectionHeading(e.target.value)}
                      className="w-full px-3 py-2 text-sm rounded-lg border border-slate-200 bg-white"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-slate-600 mb-1">
                      Section Explanation (বিস্তারিত পরামর্শ)
                    </label>
                    <textarea
                      rows={3}
                      value={postSectionBody}
                      onChange={(e) => setPostSectionBody(e.target.value)}
                      placeholder="মূল চিকিৎসা বা স্বাস্থ্য পরামর্শ..."
                      className="w-full px-3 py-2 text-sm rounded-lg border border-slate-200 bg-white"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-slate-600 mb-1">
                      Bullet Points (প্রতি লাইনে একটি করে পয়েন্ট লিখুন)
                    </label>
                    <textarea
                      rows={3}
                      value={postSectionBullets}
                      onChange={(e) => setPostSectionBullets(e.target.value)}
                      placeholder={"পর্যাপ্ত পানি ও তরল খাবার গ্রহণ করুন\nচিকিৎসকের পরামর্শ ছাড়া অ্যান্টিবায়োটিক খাবেন না"}
                      className="w-full px-3 py-2 text-sm rounded-lg border border-slate-200 bg-white"
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-xs font-bold text-slate-700 mb-1">
                    Key Takeaway Box (আর্টিকেলের নিচে হাইলাইট করা মূল বার্তা)
                  </label>
                  <textarea
                    rows={2}
                    value={postTakeaway}
                    onChange={(e) => setPostTakeaway(e.target.value)}
                    placeholder="রোগীদের জন্য এক নজরে সবচেয়ে গুরুত্বপূর্ণ টেকঅ্যাওয়ে মেসেজ..."
                    className="w-full px-3.5 py-2 text-sm rounded-xl border border-slate-200"
                  />
                </div>

                <div className="flex items-center justify-between pt-2">
                  <label className="inline-flex items-center gap-2 text-xs font-semibold text-slate-700 cursor-pointer">
                    <input
                      type="checkbox"
                      checked={postAuthorIsDoctor}
                      onChange={(e) => setPostAuthorIsDoctor(e.target.checked)}
                      className="rounded border-slate-300 text-sky-600 focus:ring-sky-500"
                    />
                    <span>Show &ldquo;Verified Doctor&rdquo; Badge on Author</span>
                  </label>

                  <button
                    type="submit"
                    disabled={actionBusy === "publish-post"}
                    className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-sky-600 hover:bg-sky-500 text-white font-bold text-sm shadow-sm transition disabled:opacity-50"
                  >
                    <Send className="w-4 h-4" />
                    <span>
                      {actionBusy === "publish-post"
                        ? "Publishing..."
                        : "Publish to Mobile App"}
                    </span>
                  </button>
                </div>
              </form>
            </div>

            {/* Right Column: Live Published Posts (5 cols) */}
            <div className="lg:col-span-5 space-y-4">
              <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-5">
                <div className="flex items-center justify-between mb-3">
                  <div>
                    <h3 className="text-base font-bold text-slate-900">
                      Published Community Posts ({posts.length})
                    </h3>
                    <p className="text-xs text-slate-500">
                      এই পোস্টগুলো সরাসরি অ্যাপের Community ট্যাবে দেখানো হচ্ছে
                    </p>
                  </div>
                </div>

                {posts.length === 0 ? (
                  <div className="py-10 text-center space-y-2">
                    <BookOpen className="w-8 h-8 text-slate-400 mx-auto" />
                    <p className="text-xs font-semibold text-slate-700">
                      ডাটাবেসে এখনো কোনো কাস্টম পোস্ট নেই
                    </p>
                    <p className="text-[11px] text-slate-500">
                      বাম পাশের ফর্মের &ldquo;Auto-Fill Sample Post&rdquo; ক্লিক করে এখনই
                      একটি টেস্ট পোস্ট পাবলিশ করুন!
                    </p>
                  </div>
                ) : (
                  <div className="space-y-3 max-h-[680px] overflow-y-auto pr-1">
                    {posts.map((post) => (
                      <div
                        key={post.id}
                        className="p-4 rounded-xl border border-slate-200 hover:border-sky-300 bg-slate-50/70 transition space-y-2"
                      >
                        <div className="flex items-start justify-between gap-2">
                          <div className="flex items-center gap-1.5 flex-wrap">
                            <span className="px-2 py-0.5 rounded-md bg-sky-100 text-sky-800 text-[11px] font-bold">
                              {post.topic_badge}
                            </span>
                            <span className="text-[11px] text-slate-500">
                              • {post.reading_time_minutes} min read
                            </span>
                          </div>
                          <button
                            onClick={() =>
                              handleDeletePost(post.id, post.title)
                            }
                            disabled={actionBusy === `del-post-${post.id}`}
                            className="text-slate-400 hover:text-rose-600 p-1 rounded"
                            title="Delete Post"
                          >
                            <Trash2 className="w-4 h-4" />
                          </button>
                        </div>

                        <h4 className="font-bold text-sm text-slate-900 leading-snug">
                          {post.title}
                        </h4>
                        <p className="text-xs text-slate-600 line-clamp-2">
                          {post.excerpt}
                        </p>

                        <div className="pt-2 border-t border-slate-200/70 flex items-center justify-between text-[11px] text-slate-500">
                          <span className="font-semibold text-slate-700">
                            ✍️ {post.author_name}
                          </span>
                          <span>
                            ❤️ {post.like_count ?? 0} • 💬{" "}
                            {Array.isArray(post.comments)
                              ? post.comments.length
                              : 0}
                          </span>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>
          </div>
        )}

        {/* ===================================================================
            TAB 3: SYSTEM OVERVIEW
        =================================================================== */}
        {activeTab === "overview" && (
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            {/* Pending Doctors Quick Queue */}
            <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-5 space-y-4">
              <div className="flex items-center justify-between">
                <div>
                  <h3 className="text-base font-bold text-slate-900">
                    Pending Doctor Verifications ({pendingDoctorsCount})
                  </h3>
                  <p className="text-xs text-slate-500">
                    ডাক্তার রেজিস্ট্রেশন করার পর ভেরিফিকেশনের অপেক্ষায় আছেন
                  </p>
                </div>
                <button
                  onClick={() => {
                    setActiveTab("doctors");
                    setDoctorFilter("pending");
                  }}
                  className="text-xs font-bold text-sky-600 hover:underline"
                >
                  View All →
                </button>
              </div>

              {doctors.filter((d) => d.verification_status === "pending")
                .length === 0 ? (
                <div className="p-6 text-center bg-slate-50 rounded-xl text-xs text-slate-500">
                  কোনো পেন্ডিং ডাক্তার ভেরিফিকেশন বাকি নেই।
                </div>
              ) : (
                <div className="space-y-2.5">
                  {doctors
                    .filter((d) => d.verification_status === "pending")
                    .slice(0, 5)
                    .map((doc) => (
                      <div
                        key={doc.user_id}
                        className="p-3.5 rounded-xl border border-amber-200 bg-amber-50/40 flex items-center justify-between gap-3"
                      >
                        <div>
                          <div className="font-bold text-sm text-slate-900">
                            {doc.full_name}
                          </div>
                          <div className="text-xs text-slate-600">
                            {doc.specialty} • BMDC:{" "}
                            <span className="font-mono font-semibold">
                              {doc.bmdc_number || "Pending"}
                            </span>
                          </div>
                        </div>
                        <div className="flex items-center gap-2 shrink-0">
                          <button
                            type="button"
                            onClick={() => openDoctorReviewModal(doc)}
                            className="px-3 py-1.5 rounded-lg bg-sky-50 hover:bg-sky-100 text-sky-700 border border-sky-200 text-xs font-bold"
                          >
                            Inspect Docs
                          </button>
                          <button
                            onClick={() =>
                              handleDoctorStatusChange(doc, "verified")
                            }
                            className="px-3 py-1.5 rounded-lg bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-bold shadow-sm"
                          >
                            Verify Now
                          </button>
                        </div>
                      </div>
                    ))}
                </div>
              )}
            </div>

            {/* Latest Community Posts */}
            <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-5 space-y-4">
              <div className="flex items-center justify-between">
                <div>
                  <h3 className="text-base font-bold text-slate-900">
                    Recent Community Health Articles ({posts.length})
                  </h3>
                  <p className="text-xs text-slate-500">
                    মোবাইল অ্যাপের কমিউনিটি ফিডে প্রকাশিত সর্বশেষ পোস্টসমূহ
                  </p>
                </div>
                <button
                  onClick={() => setActiveTab("community")}
                  className="text-xs font-bold text-sky-600 hover:underline"
                >
                  Publish New →
                </button>
              </div>

              {posts.length === 0 ? (
                <div className="p-6 text-center bg-slate-50 rounded-xl text-xs text-slate-500">
                  এখনো কোনো কমিউনিটি পোস্ট ডাটাবেসে যোগ করা হয়নি।
                </div>
              ) : (
                <div className="space-y-2.5">
                  {posts.slice(0, 5).map((p) => (
                    <div
                      key={p.id}
                      className="p-3.5 rounded-xl border border-slate-200 flex items-center justify-between gap-3"
                    >
                      <div>
                        <div className="font-bold text-sm text-slate-900 line-clamp-1">
                          {p.title}
                        </div>
                        <div className="text-xs text-slate-500">
                          {p.topic_badge} • {p.author_name}
                        </div>
                      </div>
                      <span className="px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-700 text-[11px] font-bold">
                        Live
                      </span>
                    </div>
                  ))}
                </div>
              )}
            </div>
          </div>
        )}

        {/* ===================================================================
            TAB 4: BLOOD & ANTI-SCAM MODERATION
        =================================================================== */}
        {activeTab === "blood" && (
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            {/* Active Blood Requests */}
            <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-5 space-y-4">
              <h3 className="text-base font-bold text-slate-900 flex items-center gap-2">
                <Droplets className="w-5 h-5 text-rose-600" />
                <span>Emergency Blood Requests ({bloodRequests.length})</span>
              </h3>
              <div className="space-y-3 max-h-[540px] overflow-y-auto">
                {bloodRequests.map((req) => (
                  <div
                    key={req.id}
                    className="p-3.5 rounded-xl border border-slate-200 flex items-center justify-between gap-3"
                  >
                    <div className="space-y-0.5">
                      <div className="flex items-center gap-2">
                        <span className="px-2 py-0.5 rounded bg-rose-600 text-white font-extrabold text-xs">
                          {req.blood_group}
                        </span>
                        <span className="font-bold text-sm text-slate-900">
                          {req.patient_name}
                        </span>
                        <span className="text-xs px-2 py-0.5 rounded-full bg-slate-100 text-slate-700 font-semibold">
                          {req.status}
                        </span>
                      </div>
                      <p className="text-xs text-slate-600">
                        {req.hospital_name} ({req.area}) • {req.units_needed}{" "}
                        bag(s) • 📞 {req.contact_phone}
                      </p>
                    </div>
                    {req.status === "active" && (
                      <button
                        onClick={() =>
                          handleBloodRequestStatus(req.id, "fulfilled")
                        }
                        disabled={actionBusy === `blood-${req.id}`}
                        className="px-3 py-1.5 rounded-lg bg-emerald-50 hover:bg-emerald-100 text-emerald-700 border border-emerald-200 text-xs font-bold"
                      >
                        Mark Fulfilled
                      </button>
                    )}
                  </div>
                ))}
              </div>
            </div>

            {/* Donation Offers & Anti-Scam Monitor */}
            <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-5 space-y-4">
              <h3 className="text-base font-bold text-slate-900 flex items-center gap-2">
                <HeartHandshake className="w-5 h-5 text-purple-600" />
                <span>
                  Donor Offers &amp; Anti-Fraud Monitor ({donationOffers.length})
                </span>
              </h3>
              <div className="space-y-3 max-h-[540px] overflow-y-auto">
                {donationOffers.map((off) => (
                  <div
                    key={off.id}
                    className={`p-3.5 rounded-xl border flex items-center justify-between gap-3 ${
                      off.is_flagged_fraud
                        ? "border-rose-300 bg-rose-50/60"
                        : "border-slate-200"
                    }`}
                  >
                    <div className="space-y-0.5">
                      <div className="flex items-center gap-2">
                        <span className="font-bold text-sm text-slate-900">
                          {off.donor_name} ({off.donor_blood_group})
                        </span>
                        {off.is_flagged_fraud && (
                          <span className="px-2 py-0.5 rounded-full bg-rose-600 text-white text-[11px] font-bold">
                            🚨 FRAUD FLAGGED
                          </span>
                        )}
                      </div>
                      <p className="text-xs text-slate-600">
                        Phone: {off.donor_phone} • Status:{" "}
                        <span className="font-semibold">{off.status}</span>
                        {off.progress_stage ? ` (${off.progress_stage})` : ""}
                      </p>
                      {off.fraud_reason && (
                        <p className="text-xs text-rose-700 font-semibold">
                          Report Reason: {off.fraud_reason}
                        </p>
                      )}
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}

        {/* ===================================================================
            TAB 5: APPOINTMENTS MONITOR
        =================================================================== */}
        {activeTab === "appointments" && (
          <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-5 space-y-4">
            <h3 className="text-base font-bold text-slate-900">
              Doctor Chamber Appointments ({appointments.length})
            </h3>
            {appointments.length === 0 ? (
              <div className="p-8 text-center text-xs text-slate-500">
                এখনো কোনো অ্যাপয়েন্টমেন্ট রেকর্ড নেই।
              </div>
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full text-left border-collapse text-xs">
                  <thead>
                    <tr className="border-b border-slate-200 text-slate-500 uppercase">
                      <th className="py-2.5 px-3">Serial</th>
                      <th className="py-2.5 px-3">Patient</th>
                      <th className="py-2.5 px-3">Doctor</th>
                      <th className="py-2.5 px-3">Date &amp; Slot</th>
                      <th className="py-2.5 px-3">Fee</th>
                      <th className="py-2.5 px-3">Status</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {appointments.map((a) => (
                      <tr key={a.id} className="hover:bg-slate-50">
                        <td className="py-2.5 px-3 font-bold">
                          #{a.serial_number}
                        </td>
                        <td className="py-2.5 px-3">
                          <div className="font-bold text-slate-900">
                            {a.patient_name}
                          </div>
                          <div className="text-slate-500">{a.patient_phone}</div>
                        </td>
                        <td className="py-2.5 px-3">
                          <div className="font-semibold text-slate-900">
                            {a.doctor_name}
                          </div>
                          <div className="text-slate-500">
                            {a.doctor_specialty}
                          </div>
                        </td>
                        <td className="py-2.5 px-3">
                          {a.appointment_date} • {a.time_slot}
                        </td>
                        <td className="py-2.5 px-3 font-bold">
                          ৳{a.fee_paid}
                        </td>
                        <td className="py-2.5 px-3">
                          <span className="px-2.5 py-0.5 rounded-full font-bold bg-slate-100 text-slate-800">
                            {a.status}
                          </span>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>
        )}
      </main>

      {/* =====================================================================
          MODAL: REGISTER / ADD DOCTOR FOR VERIFICATION TESTING
      ===================================================================== */}
      {showAddDoctorModal && (
        <div className="fixed inset-0 z-50 bg-slate-950/60 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-lg w-full p-6 shadow-xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between border-b border-slate-100 pb-3">
              <h3 className="text-base font-bold text-slate-900">
                Add / Register Doctor Profile
              </h3>
              <button
                onClick={() => setShowAddDoctorModal(false)}
                className="text-slate-400 hover:text-slate-600 text-sm font-bold"
              >
                ✕
              </button>
            </div>

            <form onSubmit={handleCreateDoctor} className="space-y-3 text-xs">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="font-bold text-slate-700 block mb-1">
                    Doctor Full Name *
                  </label>
                  <input
                    type="text"
                    required
                    value={newDocName}
                    onChange={(e) => setNewDocName(e.target.value)}
                    className="w-full px-3 py-2 rounded-lg border border-slate-200"
                  />
                </div>
                <div>
                  <label className="font-bold text-slate-700 block mb-1">
                    BMDC Registration No *
                  </label>
                  <input
                    type="text"
                    required
                    value={newDocBmdc}
                    onChange={(e) => setNewDocBmdc(e.target.value)}
                    className="w-full px-3 py-2 rounded-lg border border-slate-200"
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="font-bold text-slate-700 block mb-1">
                    Specialty
                  </label>
                  <input
                    type="text"
                    value={newDocSpecialty}
                    onChange={(e) => setNewDocSpecialty(e.target.value)}
                    className="w-full px-3 py-2 rounded-lg border border-slate-200"
                  />
                </div>
                <div>
                  <label className="font-bold text-slate-700 block mb-1">
                    Degrees
                  </label>
                  <input
                    type="text"
                    value={newDocDegrees}
                    onChange={(e) => setNewDocDegrees(e.target.value)}
                    className="w-full px-3 py-2 rounded-lg border border-slate-200"
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="font-bold text-slate-700 block mb-1">
                    Chamber Hospital
                  </label>
                  <input
                    type="text"
                    value={newDocHospital}
                    onChange={(e) => setNewDocHospital(e.target.value)}
                    className="w-full px-3 py-2 rounded-lg border border-slate-200"
                  />
                </div>
                <div>
                  <label className="font-bold text-slate-700 block mb-1">
                    Chamber Area
                  </label>
                  <input
                    type="text"
                    value={newDocArea}
                    onChange={(e) => setNewDocArea(e.target.value)}
                    className="w-full px-3 py-2 rounded-lg border border-slate-200"
                  />
                </div>
              </div>

              <div className="grid grid-cols-3 gap-3">
                <div>
                  <label className="font-bold text-slate-700 block mb-1">
                    New Fee (৳)
                  </label>
                  <input
                    type="number"
                    value={newDocNewFee}
                    onChange={(e) => setNewDocNewFee(Number(e.target.value))}
                    className="w-full px-3 py-2 rounded-lg border border-slate-200"
                  />
                </div>
                <div>
                  <label className="font-bold text-slate-700 block mb-1">
                    Follow-up (৳)
                  </label>
                  <input
                    type="number"
                    value={newDocFollowUpFee}
                    onChange={(e) =>
                      setNewDocFollowUpFee(Number(e.target.value))
                    }
                    className="w-full px-3 py-2 rounded-lg border border-slate-200"
                  />
                </div>
                <div>
                  <label className="font-bold text-slate-700 block mb-1">
                    Initial Status
                  </label>
                  <select
                    value={newDocInitialStatus}
                    onChange={(e) =>
                      setNewDocInitialStatus(
                        e.target.value as "pending" | "verified"
                      )
                    }
                    className="w-full px-2.5 py-2 rounded-lg border border-slate-200 bg-white"
                  >
                    <option value="pending">Pending Review</option>
                    <option value="verified">Verified (Live)</option>
                  </select>
                </div>
              </div>

              <div className="pt-3 flex items-center justify-end gap-2">
                <button
                  type="button"
                  onClick={() => setShowAddDoctorModal(false)}
                  className="px-4 py-2 rounded-xl bg-slate-100 text-slate-700 font-semibold"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={actionBusy === "create-doctor"}
                  className="px-4 py-2 rounded-xl bg-sky-600 hover:bg-sky-500 text-white font-bold"
                >
                  {actionBusy === "create-doctor"
                    ? "Saving..."
                    : "Save Doctor Profile"}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* =====================================================================
          MODAL: FULL DOCTOR VERIFICATION DOSSIER & CERTIFICATE INSPECTOR
      ===================================================================== */}
      {selectedDoctorForReview && (
        <div className="fixed inset-0 z-50 bg-slate-950/70 backdrop-blur-sm flex items-center justify-center p-3 sm:p-6">
          <div className="bg-white rounded-2xl max-w-5xl w-full max-h-[92vh] flex flex-col shadow-2xl border border-slate-200 overflow-hidden">
            {/* Modal Top Header */}
            <div className="bg-slate-900 text-white px-6 py-4 flex items-center justify-between gap-4 shrink-0">
              <div className="flex items-center gap-3.5">
                {selectedDoctorForReview.avatar_url &&
                selectedDoctorForReview.avatar_url.startsWith("http") ? (
                  <button
                    type="button"
                    onClick={() =>
                      openLightbox(
                        `${selectedDoctorForReview.full_name} — Portrait Photo`,
                        selectedDoctorForReview.avatar_url!
                      )
                    }
                    className="relative group shrink-0"
                  >
                    <img
                      src={selectedDoctorForReview.avatar_url}
                      alt={selectedDoctorForReview.full_name}
                      className="w-14 h-14 rounded-full object-cover border-2 border-sky-400"
                    />
                    <span className="absolute inset-0 rounded-full bg-black/40 opacity-0 group-hover:opacity-100 flex items-center justify-center transition">
                      <ZoomIn className="w-4 h-4 text-white" />
                    </span>
                  </button>
                ) : (
                  <div className="w-14 h-14 rounded-full bg-sky-500/20 text-sky-300 font-bold text-lg flex items-center justify-center border border-sky-400/40 shrink-0">
                    {selectedDoctorForReview.full_name
                      .replace(/^Dr\.\s*/i, "")
                      .split(" ")
                      .map((p) => p[0] || "")
                      .slice(0, 2)
                      .join("")
                      .toUpperCase() || "DR"}
                  </div>
                )}

                <div>
                  <div className="flex items-center gap-2 flex-wrap">
                    <h3 className="text-lg font-extrabold tracking-tight">
                      {selectedDoctorForReview.full_name}
                    </h3>
                    <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold uppercase bg-white/15 text-sky-200">
                      {selectedDoctorForReview.verification_status}
                    </span>
                  </div>
                  <p className="text-xs text-slate-300 mt-0.5">
                    BMDC Verification Dossier • User ID:{" "}
                    <span className="font-mono text-slate-200">
                      {selectedDoctorForReview.user_id}
                    </span>
                  </p>
                </div>
              </div>

              <button
                type="button"
                onClick={() => setSelectedDoctorForReview(null)}
                className="p-2 rounded-xl bg-white/10 hover:bg-white/20 text-white transition"
                title="Close Inspector"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            {/* Modal Scrollable Body */}
            <div className="flex-1 overflow-y-auto p-6 grid grid-cols-1 lg:grid-cols-12 gap-6">
              {/* Left Column: All Submitted Details + Checklist (5 cols) */}
              <div className="lg:col-span-5 space-y-4">
                {/* BMDC Highlight Card */}
                <div className="p-4 rounded-xl bg-sky-50 border border-sky-200 space-y-2">
                  <div className="flex items-center justify-between">
                    <span className="text-[11px] font-bold uppercase tracking-wide text-sky-700">
                      BMDC Registration Number
                    </span>
                    <a
                      href="https://verify.bmdc.org.bd/"
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-sky-600 hover:bg-sky-700 text-white text-[11px] font-bold transition"
                    >
                      <span>Verify on BMDC.org.bd</span>
                      <ExternalLink className="w-3 h-3" />
                    </a>
                  </div>
                  <div className="text-xl font-mono font-black text-slate-900">
                    {selectedDoctorForReview.bmdc_number || "Not Submitted"}
                  </div>
                  <p className="text-[11px] text-slate-600">
                    Submitted:{" "}
                    {formatDateTime(
                      selectedDoctorForReview.verification_submitted_at
                    )}
                  </p>
                </div>

                {/* Personal & Contact Info */}
                <div className="p-4 rounded-xl bg-slate-50 border border-slate-200 space-y-2.5 text-xs">
                  <h4 className="font-bold text-slate-900 uppercase tracking-wide text-[11px] border-b border-slate-200 pb-1.5">
                    Personal, Contact &amp; Academic Credentials
                  </h4>
                  <div className="grid grid-cols-2 gap-y-2 gap-x-3">
                    <div>
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Legal Name
                      </span>
                      <span className="font-bold text-slate-900">
                        {selectedDoctorForReview.full_name}
                      </span>
                    </div>
                    <div>
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Qualification
                      </span>
                      <span className="font-bold text-slate-900">
                        {selectedDoctorForReview.degrees || "MBBS"}
                      </span>
                    </div>
                    <div className="col-span-2">
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Medical College / Institution
                      </span>
                      <span className="font-bold text-slate-900">
                        {selectedDoctorForReview.medical_institution ||
                          "Not Provided"}
                      </span>
                    </div>
                    <div>
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Claimed Specialty
                      </span>
                      <span className="font-bold text-sky-700">
                        {selectedDoctorForReview.specialty ||
                          "General Medicine"}
                      </span>
                    </div>
                    <div>
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Designation
                      </span>
                      <span className="font-semibold text-slate-800">
                        {selectedDoctorForReview.designation || "Consultant"}
                      </span>
                    </div>
                    <div>
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Clinical Experience
                      </span>
                      <span className="font-bold text-slate-900">
                        {selectedDoctorForReview.experience_years > 0
                          ? `${selectedDoctorForReview.experience_years} ${
                              selectedDoctorForReview.experience_years === 1
                                ? "Year"
                                : "Years"
                            }`
                          : "Newly Registered (< 1 Year)"}
                      </span>
                    </div>
                    <div className="col-span-2">
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Registered Email
                      </span>
                      <span className="font-semibold text-slate-800">
                        {selectedDoctorForReview.email || "Not Available"}
                      </span>
                    </div>
                    <div className="col-span-2">
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Registered Mobile
                      </span>
                      <span className="font-mono font-semibold text-slate-800">
                        {selectedDoctorForReview.phone || "Not Available"}
                      </span>
                    </div>
                  </div>
                </div>

                {/* Practice & Chamber Info */}
                <div className="p-4 rounded-xl bg-slate-50 border border-slate-200 space-y-2.5 text-xs">
                  <h4 className="font-bold text-slate-900 uppercase tracking-wide text-[11px] border-b border-slate-200 pb-1.5">
                    Practice &amp; Chamber Configuration
                  </h4>
                  <div className="grid grid-cols-2 gap-y-2 gap-x-3">
                    <div className="col-span-2">
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Consultation Mode
                      </span>
                      <span className="font-bold text-emerald-700">
                        {selectedDoctorForReview.consultation_mode ||
                          "Online Video Consultation"}
                      </span>
                    </div>
                    <div className="col-span-2">
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Affiliated Hospital / Chamber
                      </span>
                      <span className="font-semibold text-slate-800">
                        {selectedDoctorForReview.chamber_hospital || "Not Set"} •{" "}
                        {selectedDoctorForReview.chamber_area || "Dhaka"} (
                        {selectedDoctorForReview.chamber_room || "Room N/A"})
                      </span>
                    </div>
                    <div>
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Visiting Hours
                      </span>
                      <span className="font-semibold text-slate-800">
                        {selectedDoctorForReview.visiting_start_time} -{" "}
                        {selectedDoctorForReview.visiting_end_time}
                      </span>
                    </div>
                    <div>
                      <span className="text-slate-400 block text-[10px] uppercase font-semibold">
                        Fees (New / Follow-up)
                      </span>
                      <span className="font-bold text-slate-900">
                        ৳{selectedDoctorForReview.new_patient_fee} / ৳
                        {selectedDoctorForReview.follow_up_fee}
                      </span>
                    </div>
                  </div>
                </div>

                {/* Admin Verification Checklist */}
                <div className="p-4 rounded-xl bg-emerald-50/50 border border-emerald-200 space-y-2 text-xs">
                  <h4 className="font-bold text-emerald-900 uppercase tracking-wide text-[11px] flex items-center gap-1.5">
                    <ClipboardCheck className="w-4 h-4 text-emerald-600" />
                    Admin Pre-Approval Checklist
                  </h4>
                  {[
                    {
                      key: "bmdcMatch" as const,
                      label:
                        "BMDC Registration Number verified on BMDC portal",
                    },
                    {
                      key: "certificateClear" as const,
                      label:
                        "BMDC Certificate scan is clear & name matches legal name",
                    },
                    {
                      key: "degreeValid" as const,
                      label:
                        "Primary Degree & Specialty certificates match institution",
                    },
                    {
                      key: "portraitValid" as const,
                      label: "Formal doctor portrait photo is authentic & clear",
                    },
                  ].map((item) => (
                    <label
                      key={item.key}
                      className="flex items-start gap-2 cursor-pointer text-slate-700"
                    >
                      <input
                        type="checkbox"
                        checked={reviewChecklist[item.key]}
                        onChange={(e) =>
                          setReviewChecklist((prev) => ({
                            ...prev,
                            [item.key]: e.target.checked,
                          }))
                        }
                        className="mt-0.5 rounded border-slate-300 text-emerald-600 focus:ring-emerald-500"
                      />
                      <span>{item.label}</span>
                    </label>
                  ))}
                </div>
              </div>

              {/* Right Column: Large Uploaded Certificates & Portrait Gallery (7 cols) */}
              <div className="lg:col-span-7 space-y-4">
                <div className="flex items-center justify-between">
                  <h4 className="text-sm font-extrabold text-slate-900 flex items-center gap-2">
                    <FileCheck2 className="w-4 h-4 text-sky-600" />
                    <span>
                      Uploaded Certificates &amp; Identity Photos (
                      {
                        parseVerificationDocs(
                          selectedDoctorForReview.verification_docs
                        ).length
                      }{" "}
                      Documents)
                    </span>
                  </h4>
                  <span className="text-[11px] text-slate-500">
                    Click any image to zoom full screen
                  </span>
                </div>

                {/* Portrait Photo Card */}
                {selectedDoctorForReview.avatar_url &&
                  selectedDoctorForReview.avatar_url.startsWith("http") && (
                    <div className="rounded-xl border border-slate-200 overflow-hidden bg-slate-50">
                      <div className="px-3.5 py-2 bg-white border-b border-slate-200 flex items-center justify-between">
                        <span className="text-xs font-bold text-slate-800">
                          1. Formal Doctor Portrait Photo
                        </span>
                        <div className="flex items-center gap-2">
                          <button
                            type="button"
                            onClick={() =>
                              openLightbox(
                                `${selectedDoctorForReview.full_name} — Portrait Photo`,
                                selectedDoctorForReview.avatar_url!
                              )
                            }
                            className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-sky-50 hover:bg-sky-100 text-sky-700 text-[11px] font-bold"
                          >
                            <ZoomIn className="w-3.5 h-3.5" />
                            Zoom
                          </button>
                          <a
                            href={selectedDoctorForReview.avatar_url}
                            target="_blank"
                            rel="noopener noreferrer"
                            className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-700 text-[11px] font-semibold"
                          >
                            <ExternalLink className="w-3 h-3" />
                            Open
                          </a>
                        </div>
                      </div>
                      <div className="p-3 flex justify-center bg-slate-100/70">
                        <img
                          src={selectedDoctorForReview.avatar_url}
                          alt="Doctor portrait"
                          onClick={() =>
                            openLightbox(
                              `${selectedDoctorForReview.full_name} — Portrait Photo`,
                              selectedDoctorForReview.avatar_url!
                            )
                          }
                          className="max-h-56 rounded-xl object-contain cursor-zoom-in shadow-sm border border-slate-200"
                        />
                      </div>
                    </div>
                  )}

                {/* Uploaded Certificates */}
                {parseVerificationDocs(
                  selectedDoctorForReview.verification_docs
                ).length === 0 ? (
                  <div className="p-10 rounded-xl border-2 border-dashed border-slate-200 text-center space-y-2 bg-slate-50">
                    <FileText className="w-10 h-10 text-slate-400 mx-auto" />
                    <p className="text-sm font-bold text-slate-700">
                      কোনো সার্টিফিকেট এখনো আপলোড করা হয়নি
                    </p>
                    <p className="text-xs text-slate-500">
                      ডাক্তার অ্যাপের ভেরিফিকেশন ফর্ম সাবমিট করলে তাঁর BMDC ও ডিগ্রি
                      সার্টিফিকেটের ছবি এখানে বড় করে দেখা যাবে।
                    </p>
                  </div>
                ) : (
                  <div className="space-y-4">
                    {parseVerificationDocs(
                      selectedDoctorForReview.verification_docs
                    ).map((cert, idx) => (
                      <div
                        key={idx}
                        className="rounded-xl border border-slate-200 overflow-hidden bg-slate-50"
                      >
                        <div className="px-3.5 py-2.5 bg-white border-b border-slate-200 flex items-center justify-between gap-2">
                          <span className="text-xs font-bold text-slate-900">
                            {idx + 2}. {cert.label}
                          </span>
                          {cert.url && (
                            <div className="flex items-center gap-2">
                              {cert.isImage && (
                                <button
                                  type="button"
                                  onClick={() =>
                                    openLightbox(
                                      `${selectedDoctorForReview.full_name} — ${cert.label}`,
                                      cert.url!
                                    )
                                  }
                                  className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-sky-50 hover:bg-sky-100 text-sky-700 text-[11px] font-bold"
                                >
                                  <ZoomIn className="w-3.5 h-3.5" />
                                  Zoom Fullscreen
                                </button>
                              )}
                              <a
                                href={cert.url}
                                target="_blank"
                                rel="noopener noreferrer"
                                className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-700 text-[11px] font-semibold"
                              >
                                <ExternalLink className="w-3 h-3" />
                                Open Original
                              </a>
                            </div>
                          )}
                        </div>

                        {cert.url && cert.isImage ? (
                          <div className="p-3 flex justify-center bg-slate-100/80">
                            <img
                              src={cert.url}
                              alt={cert.label}
                              onClick={() =>
                                openLightbox(
                                  `${selectedDoctorForReview.full_name} — ${cert.label}`,
                                  cert.url!
                                )
                              }
                              className="max-h-72 w-auto rounded-lg object-contain cursor-zoom-in shadow-sm border border-slate-200 bg-white"
                            />
                          </div>
                        ) : (
                          <div className="p-5 text-center text-xs text-slate-600">
                            📄 {cert.label}
                            {cert.url && (
                              <div className="mt-2">
                                <a
                                  href={cert.url}
                                  target="_blank"
                                  rel="noopener noreferrer"
                                  className="text-sky-600 font-bold underline"
                                >
                                  Open Document File ↗
                                </a>
                              </div>
                            )}
                          </div>
                        )}
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>

            {/* Sticky Bottom Decision Bar */}
            <div className="bg-slate-50 border-t border-slate-200 px-6 py-4 flex flex-col md:flex-row items-stretch md:items-center justify-between gap-3 shrink-0">
              <div className="flex-1 flex items-center gap-2">
                <input
                  type="text"
                  value={reviewRejectionNote}
                  onChange={(e) => setReviewRejectionNote(e.target.value)}
                  placeholder="Optional rejection reason (if rejecting, doctor sees this in app)..."
                  className="flex-1 px-3 py-2 text-xs rounded-xl border border-slate-300 bg-white focus:outline-none focus:ring-2 focus:ring-rose-400"
                />
                <button
                  type="button"
                  disabled={
                    actionBusy === `doc-${selectedDoctorForReview.user_id}`
                  }
                  onClick={async () => {
                    await handleDoctorStatusChange(
                      selectedDoctorForReview,
                      "rejected",
                      reviewRejectionNote
                    );
                  }}
                  className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-rose-600 hover:bg-rose-500 text-white text-xs font-bold shadow-sm transition disabled:opacity-50 shrink-0"
                >
                  <XCircle className="w-4 h-4" />
                  <span>Reject Submission</span>
                </button>
              </div>

              <div className="flex items-center gap-2 justify-end">
                {selectedDoctorForReview.verification_status === "verified" ? (
                  <button
                    type="button"
                    disabled={
                      actionBusy === `doc-${selectedDoctorForReview.user_id}`
                    }
                    onClick={() =>
                      handleDoctorStatusChange(
                        selectedDoctorForReview,
                        "pending"
                      )
                    }
                    className="inline-flex items-center gap-1.5 px-4 py-2.5 rounded-xl bg-amber-500 hover:bg-amber-600 text-white text-xs font-bold shadow-sm transition"
                  >
                    <Clock className="w-4 h-4" />
                    <span>Move Back to Pending</span>
                  </button>
                ) : (
                  <button
                    type="button"
                    disabled={
                      actionBusy === `doc-${selectedDoctorForReview.user_id}`
                    }
                    onClick={async () => {
                      await handleDoctorStatusChange(
                        selectedDoctorForReview,
                        "verified"
                      );
                    }}
                    className="inline-flex items-center gap-1.5 px-5 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-extrabold shadow transition disabled:opacity-50"
                  >
                    <CheckCircle2 className="w-4 h-4" />
                    <span>Approve &amp; Verify Doctor (Go Live in App)</span>
                  </button>
                )}
              </div>
            </div>
          </div>
        </div>
      )}

      {/* =====================================================================
          FULL-SCREEN CERTIFICATE & PHOTO ZOOM LIGHTBOX
      ===================================================================== */}
      {lightboxMedia && (
        <div
          className="fixed inset-0 z-[60] bg-slate-950/90 backdrop-blur-md flex flex-col"
          onClick={() => setLightboxMedia(null)}
        >
          {/* Lightbox Toolbar */}
          <div
            className="px-5 py-3.5 bg-slate-900/90 border-b border-slate-800 text-white flex items-center justify-between gap-4 shrink-0"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="font-bold text-sm truncate">
              {lightboxMedia.title}
            </div>
            <div className="flex items-center gap-2 shrink-0">
              <button
                type="button"
                onClick={() =>
                  setLightboxZoom((z) => Math.max(0.5, Number((z - 0.25).toFixed(2))))
                }
                className="p-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-white"
                title="Zoom Out"
              >
                <ZoomOut className="w-4 h-4" />
              </button>
              <span className="text-xs font-mono font-bold px-2 min-w-[48px] text-center">
                {Math.round(lightboxZoom * 100)}%
              </span>
              <button
                type="button"
                onClick={() =>
                  setLightboxZoom((z) => Math.min(3, Number((z + 0.25).toFixed(2))))
                }
                className="p-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-white"
                title="Zoom In"
              >
                <ZoomIn className="w-4 h-4" />
              </button>
              <a
                href={lightboxMedia.url}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg bg-sky-600 hover:bg-sky-500 text-white text-xs font-bold"
              >
                <span>Open Original</span>
                <ExternalLink className="w-3.5 h-3.5" />
              </a>
              <button
                type="button"
                onClick={() => setLightboxMedia(null)}
                className="p-2 rounded-lg bg-rose-600/80 hover:bg-rose-600 text-white"
                title="Close"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
          </div>

          {/* Scrollable Zoomable Canvas */}
          <div
            className="flex-1 overflow-auto flex items-center justify-center p-6"
            onClick={(e) => e.stopPropagation()}
          >
            <img
              src={lightboxMedia.url}
              alt={lightboxMedia.title}
              style={{
                transform: `scale(${lightboxZoom})`,
                transformOrigin: "center center",
              }}
              className="max-h-[80vh] max-w-full rounded-xl shadow-2xl transition-transform duration-150 bg-white"
            />
          </div>
        </div>
      )}
    </div>
  );
}

