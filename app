import React, { useState, useEffect, useRef } from 'react';
import { initializeApp } from 'firebase/app';
import { getAuth, signInAnonymously, signInWithCustomToken, onAuthStateChanged } from 'firebase/auth';
import { getFirestore, doc, setDoc, updateDoc, onSnapshot, collection, query, addDoc, deleteDoc, getDocs } from 'firebase/firestore';

// Define global variables for Firebase configuration and app ID
const firebaseConfig = typeof __firebase_config !== 'undefined' ? JSON.parse(__firebase_config) : {};
const appId = typeof __app_id !== 'undefined' ? __app_id : 'default-app-id';
const initialAuthToken = typeof __initial_auth_token !== 'undefined' ? initialAuthToken : null;

// Pre-defined questions, categorized
const predefinedQuestionsByCategory = {
    light: [
        "Skill apa yang lagi pengen banget kamu pelajari sekarang?",
        "Makanan favoritmu yang bikin nyaman (comfort food) apa?",
        "Ada kebiasaan yang kamu lakuin tiap hari ga?",
        "Apa yang ngebantu kamu biar bisa tidur?",
        "Lagu apa yang langsung bisa mengubah suasana hati kamu jadi lebih baik?",
        "Film atau serial apa yang udah kamu tonton berkali-kali tapi nggak pernah bosen?",
        "Kamu punya hobi atau minat yang lagi kamu tekuni sekarang?",
        "Gimana cara paling enak buat kamu melepas penat setelah seharian penuh?",
        "Apa satu hal kecil yang langsung bikin hari kamu cerah?",
        "Bayangin kamu tiba-tiba ketemu beruang bisa ngomong pas lagi jalan di hutan. Dia ngomong apa?",
        "Mendingan tiap Sabtu pagi sama bosmu atau tiap Sabtu pagi lari 5K?",
        "Kalo kamu bisa punya kekuatan super, mau jadi apa dan kenapa?",
        "Kalo kamu menang lotre besok, apa hal pertama yang kamu lakuin?",
        "Keterampilan apa yang pengen kamu kembangin buat karier kamu?",
        "Mendingan menyutradarai film atau jadi pemeran utamanya?",
        "Kalo kamu punya sumber daya tak terbatas, masalah apa yang bakal kamu coba pecahin?",
        "Apa satu hal yang selalu pengen kamu lakuin tapi belum kesampaian?",
        "Masalah apa di dunia ini yang pengen banget kamu pecahin?",
        "Pengeluaran yang paling berhargamu apa? (Selain HP ya!)",
        "Hal favoritmu yang kamu lakuin kalau lagi sendirian apa?",
        "Kalau nonton film, kamu lebih suka diam atau sambil nanya-nanya terus?",
        "Teori konspirasi apa yang menurutmu sebenarnya beneran terjadi?",
        "Kapan terakhir kali kamu begadang semalaman, dan kenapa?",
        "Sebutkan 5 tempat yang paling ingin kamu kunjungi?",
        "Kalau lagi hari Minggu hujan, kamu biasanya ngapain?",
        "Lagu karaoke andalanmu apa?",
        "Apa bagian favoritmu dari wajahmu?",
        "Kalau diberikan kesempatan, lebih memilih balik ke masa lalu atau pergi ke masa depan, akan milih yang mana?",
    ],
    personal: [
        "Lagu apa yang paling menggambarkan hidupmu?",
        "Menurut kamu, lagu yang ngedeskripsikan aku itu apa?",
        "Siapa orang paling royal/dermawan yang kamu kenal?",
        "Apa satu hal kecil yang selalu bisa mencerahkan harimu?",
        "Jika kita bisa pergi ke mana saja di dunia sekarang, ke mana dan mengapa?",
        "Apa satu hal yang orang lain mungkin nggak nyangka kalau kamu jago di bidang itu?",
        "Kampung halamanmu dulu kayak gimana?",
        "Masalah paling parah apa yang pernah kamu alami waktu sekolah?",
        "Apa satu hal yang selalu bikin kamu kesal, meskipun itu hal kecil?",
        "Ada nggak tempat atau masa di hidupmu yang pengen banget kamu balik ke sana?",
        "Siapa sih yang paling bikin kamu happy?",
        "Apa sesuatu yang baru yang kamu pelajari tentang diri kamu baru-baru ini?",
        "Kualitas apa yang ingin kamu kembangkan lebih banyak dalam diri kamu?",
        "Kenangan lucu apa yang kita bagikan?",
        "Satu hal apa yang nggak akan pernah bisa kamu lepasin?",
        "Menurut kamu, arti teman yang baik itu kayak gimana?",
        "Apa satu pelajaran hidup paling berharga yang pernah kamu dapetin?",
        "Sifat atau kebiasaan apa dari orang lain yang paling kamu kagumi?",
        "Kalau kamu bisa mengubah satu hal di hidupmu, apa itu?",
        "Di antara teman-temanmu, kamu paling dikenal karena apa?",
        "Sesuatu yang kamu beneran payah banget melakukannya apa?",
        "Kesalahpahaman (misconception) terbesar orang-orang tentang kamu apa?",
        "Ada ga perlakuan baik dari orang lain yang berkesan di hatimu?",
        "Urutkan dari yang paling penting sampai yang paling tidak penting: waktu, uang, kesehatan",
        "Satu hal yang salah di dunia ini dan ingin kamu perbaiki apa?",
        "Menurutmu, sesuatu yang paling kamu paling jago apa, walaupun orang lain gak setuju?",
        "Jika kamu punya buku autobiografi tentang dirimu, kira-kira judulnya apa?",
        "Apa yang ingin kamu capai tahun ini?",
        "Lebih memilih kencan di rumah atau kencan di luar rumah?",
        "Hal apa yang kamu syukuri orangtuamu ga tau?",
        "Apa hal terakhir yang bikin kamu senyum?",
        "Satu hal yang pernah kamu lakukan dan gak akan pernah kamu lakukan lagi apa (kapok)?",
    ],
    deep: [
        "Momen apa saat kamu ngerasa beneran bangga dengan kamu sendiri?",
        "Ada teman atau anggota keluarga yang kamu rasa paling bertanggung jawab buat kamu nggak?",
        "Tempat mana yang bikin kamu ngerasa paling nyaman atau jadi diri sendiri?",
        "Kamu biasanya jadi pihak yang mutusin (heart-breaker) atau yang diputusin (heart-broken)?",
        "Gimana pandangan spiritualmu?",
        "Weekend yang sempurna menurutmu kayak gimana?",
        "Apa bagian terbaik dari menjalin hubungan pacaran?",
        "Satu hal apa yang kita punya bareng dan kamu suka banget?",
        "Kamu nyaman nggak sih dengan nunjukkin kemesraan di depan umum?",
        "Apa yang kamu cari dari seorang pasangan?",
        "Gimana sih cara keluargamu nunjukkin rasa sayangnya?",
        "Apa yang kamu cari dari seseorang yang ada di dekatmu?",
        "Kamu pernah punya pengalaman gagal yang justru jadi titik balik terbesarmu?",
        "Gimana caramu ngadepin konflik di hubungan?",
        "Apa hal yang kamu syukuri banget dari hidupmu sekarang?",
        "Hal-hal apa aja yang bikin kamu khawatir?",
        "Kalo kamu bisa makan malam sama tiga orang (hidup atau udah meninggal), siapa aja mereka?",
        "Gimana kamu tahu kalau kamu beneran suka sama seseorang?",
        "Kalau dunia sisa 3 hari sebelum kiamat, kamu bakal ngapain, terus kira-kira gimana perasaanmu?",
        "Apa satu hal tentang aku yang kalau kamu tahu, bakal bikin kamu semangat buat ngajak kencan?",
    ]
};

function App() {
    const [db, setDb] = useState(null);
    const [auth, setAuth] = useState(null);
    const [userId, setUserId] = useState(null);
    const [cards, setCards] = useState([]); // Stores all cards
    const [currentCardId, setCurrentCardId] = useState(null); // Track the ID of the currently displayed card
    const [showAddQuestionModal, setShowAddQuestionModal] = useState(false);
    const [newQuestionText, setNewQuestionText] = useState('');
    const [showFavorites, setShowFavorites] = useState(false);
    const [selectedCategory, setSelectedCategory] = useState('all'); // New state for category
    const [isLoading, setIsLoading] = useState(true);
    const [message, setMessage] = useState('');
    const [showMessageModal, setShowMessageModal] = useState(false);

    const cardRef = useRef(null); // Ref for the card element for animation

    // State for swipe functionality
    const [touchStartX, setTouchStartX] = useState(0);
    const [touchCurrentX, setTouchCurrentX] = useState(0);

    // Derived state for cards currently being displayed (all or favorites)
    const displayedCards = cards.filter(card => {
        const isFavoriteMatch = !showFavorites || card.isFavorite;
        const isCategoryMatch = selectedCategory === 'all' || card.category === selectedCategory;
        return isFavoriteMatch && isCategoryMatch;
    });

    // Calculate the currentCardIndex based on currentCardId and displayedCards
    const currentCardIndex = displayedCards.findIndex(card => card.id === currentCardId);
    const currentDisplayedCard = currentCardIndex !== -1 ? displayedCards[currentCardIndex] : null;

    // Initialize Firebase and authenticate
    useEffect(() => {
        const initializeFirebase = async () => {
            try {
                const app = initializeApp(firebaseConfig);
                const firestore = getFirestore(app);
                const authentication = getAuth(app);

                setDb(firestore);
                setAuth(authentication);

                const unsubscribeAuth = onAuthStateChanged(authentication, async (user) => {
                    if (user) {
                        setUserId(user.uid);
                    } else {
                        if (!initialAuthToken) {
                            await signInAnonymously(authentication);
                        }
                    }
                });

                if (initialAuthToken) {
                    await signInWithCustomToken(authentication, initialAuthToken);
                }

                return () => unsubscribeAuth();
            } catch (error) {
                console.error("Error initializing Firebase:", error);
                showMessage("Gagal menginisialisasi aplikasi. Silakan coba lagi nanti.");
                setIsLoading(false);
            }
        };

        initializeFirebase();
    }, []);

    // Fetch and manage cards with real-time listener
    useEffect(() => {
        if (!db || !userId) {
            return;
        }

        const userCardsCollectionRef = collection(db, `artifacts/${appId}/users/${userId}/cards`);

        const checkAndAddPredefined = async () => {
            try {
                const q = query(userCardsCollectionRef);
                const querySnapshot = await getDocs(q);
                if (querySnapshot.empty) {
                    console.log("Adding predefined questions...");
                    let order = 0;
                    for (const category of Object.keys(predefinedQuestionsByCategory)) {
                        for (const questionText of predefinedQuestionsByCategory[category]) {
                            await addDoc(userCardsCollectionRef, {
                                question: questionText,
                                isCustom: false,
                                isFavorite: false,
                                heartLevel: 0,
                                category: category,
                                displayOrder: order++,
                                timestamp: Date.now(),
                            });
                        }
                    }
                    console.log("Predefined questions added.");
                }
            } catch (error) {
                console.error("Error checking/adding predefined questions:", error);
                showMessage("Gagal memuat pertanyaan awal.");
            }
        };

        checkAndAddPredefined();

        const unsubscribeSnapshot = onSnapshot(userCardsCollectionRef, (snapshot) => {
            const fetchedCards = snapshot.docs.map(doc => ({
                id: doc.id,
                ...doc.data()
            }));

            // Custom sorting logic:
            // 1. Predefined questions (with displayOrder) first, sorted by displayOrder
            // 2. Custom questions (without displayOrder) second, sorted by timestamp (newest first)
            fetchedCards.sort((a, b) => {
                if (a.displayOrder !== undefined && b.displayOrder !== undefined) {
                    return a.displayOrder - b.displayOrder; // Both are predefined, sort by displayOrder
                } else if (a.displayOrder !== undefined) {
                    return -1; // 'a' is predefined, 'b' is custom, 'a' comes first
                } else if (b.displayOrder !== undefined) {
                    return 1; // 'b' is predefined, 'a' is custom, 'b' comes first
                } else {
                    return (b.timestamp || 0) - (a.timestamp || 0); // Both are custom, sort by timestamp (newest first)
                }
            });

            setCards(fetchedCards);
            setIsLoading(false);

            // If currentCardId is null (first load or no card selected), set it to the first card's ID
            // Or if the currently displayed card was deleted or is no longer in the fetched list, reset to first
            if (currentCardId === null && fetchedCards.length > 0) {
                setCurrentCardId(fetchedCards[0].id);
            } else if (currentCardId !== null && fetchedCards.findIndex(card => card.id === currentCardId) === -1) {
                setCurrentCardId(fetchedCards.length > 0 ? fetchedCards[0].id : null);
            }
        }, (error) => {
            console.error("Error fetching cards:", error);
            showMessage("Gagal memuat kartu. Harap periksa koneksi Anda.");
            setIsLoading(false);
        });

        return () => unsubscribeSnapshot();
    }, [db, userId]);

    // Effect to handle changes in showFavorites or when cards data changes,
    // ensuring the currentCardId is valid for the new filter/data.
    useEffect(() => {
        if (displayedCards.length === 0) {
            setCurrentCardId(null); // No cards to display in this view
            return;
        }

        if (currentCardId === null || displayedCards.findIndex(card => card.id === currentCardId) === -1) {
            setCurrentCardId(displayedCards[0].id);
        }
    }, [showFavorites, selectedCategory, cards]);

    const showMessage = (msg) => {
        setMessage(msg);
        setShowMessageModal(true);
    };

    const closeMessageModal = () => {
        setShowMessageModal(false);
        setMessage('');
    };

    const handleNextCard = () => {
        if (displayedCards.length === 0) return;

        const nextIndex = (currentCardIndex + 1) % displayedCards.length;
        if (cardRef.current) {
            cardRef.current.classList.add('animate-slide-out');
            cardRef.current.addEventListener('animationend', () => {
                cardRef.current.classList.remove('animate-slide-out');
                setCurrentCardId(displayedCards[nextIndex].id);
                cardRef.current.style.transform = 'translateX(0px)';
            }, { once: true });
        } else {
            setCurrentCardId(displayedCards[nextIndex].id);
        }
    };

    const handlePrevCard = () => {
        if (displayedCards.length === 0) return;

        const prevIndex = (currentCardIndex - 1 + displayedCards.length) % displayedCards.length;
        if (cardRef.current) {
            cardRef.current.classList.add('animate-slide-out-left');
            cardRef.current.addEventListener('animationend', () => {
                cardRef.current.classList.remove('animate-slide-out-left');
                setCurrentCardId(displayedCards[prevIndex].id);
                cardRef.current.style.transform = 'translateX(0px)';
            }, { once: true });
        } else {
            setCurrentCardId(displayedCards[prevIndex].id);
        }
    };

    const handleTouchStart = (e) => {
        setTouchStartX(e.touches[0].clientX);
        setTouchCurrentX(e.touches[0].clientX);
        if (cardRef.current) {
            cardRef.current.style.transition = 'none';
        }
    };

    const handleTouchMove = (e) => {
        if (touchStartX === 0) return;

        const currentX = e.touches[0].clientX;
        const diffX = currentX - touchStartX;
        setTouchCurrentX(currentX);
        if (cardRef.current) {
            cardRef.current.style.transform = `translateX(${diffX}px)`;
        }
    };

    const handleTouchEnd = () => {
        if (touchStartX === 0) return;

        const swipeDistance = touchCurrentX - touchStartX;
        const swipeThreshold = 75;

        if (cardRef.current) {
            cardRef.current.style.transition = 'transform 0.3s ease-out';
        }

        if (swipeDistance > swipeThreshold) {
            handlePrevCard();
        } else if (swipeDistance < -swipeThreshold) {
            handleNextCard();
        } else {
            if (cardRef.current) {
                cardRef.current.style.transform = 'translateX(0px)';
            }
        }

        setTouchStartX(0);
        setTouchCurrentX(0);
    };

    const handleToggleFavorite = async (cardId, currentFavoriteStatus) => {
        if (!db || !userId) {
            showMessage("Aplikasi belum siap. Harap tunggu.");
            return;
        }
        try {
            const cardDocRef = doc(db, `artifacts/${appId}/users/${userId}/cards`, cardId);
            await updateDoc(cardDocRef, { isFavorite: !currentFavoriteStatus });
            showMessage(`Pertanyaan ${!currentFavoriteStatus ? 'ditambahkan ke' : 'dihapus dari'} favorit!`);
        } catch (error) {
            console.error("Error toggling favorite:", error);
            showMessage("Gagal memperbarui status favorit.");
        }
    };

    const handleAddQuestion = async () => {
        if (!db || !userId) {
            showMessage("Aplikasi belum siap. Harap tunggu.");
            return;
        }
        if (newQuestionText.trim() === '') {
            showMessage("Silakan masukkan pertanyaan.");
            return;
        }
        try {
            const userCardsCollectionRef = collection(db, `artifacts/${appId}/users/${userId}/cards`);
            const newDocRef = await addDoc(userCardsCollectionRef, {
                question: newQuestionText.trim(),
                isCustom: true,
                isFavorite: false,
                heartLevel: 0,
                timestamp: Date.now(),
            });
            setNewQuestionText('');
            setShowAddQuestionModal(false);
            showMessage("Pertanyaan kustom berhasil ditambahkan!");
            setCurrentCardId(newDocRef.id);
        } catch (error) {
            console.error("Error adding custom question:", error);
            showMessage("Gagal menambahkan pertanyaan kustom.");
        }
    };

    const handleDeleteCard = async (cardId) => {
        if (!db || !userId) {
            showMessage("Aplikasi belum siap. Harap tunggu.");
            return;
        }
        if (window.confirm("Apakah Anda yakin ingin menghapus pertanyaan ini?")) {
            try {
                const cardDocRef = doc(db, `artifacts/${appId}/users/${userId}/cards`, cardId);
                await deleteDoc(cardDocRef);
                showMessage("Pertanyaan berhasil dihapus!");
            } catch (error) {
                console.error("Error deleting card:", error);
                showMessage("Gagal menghapus pertanyaan.");
            }
        }
    };

    if (isLoading) {
        return (
            <div className="flex items-center justify-center min-h-screen bg-rose-50 text-rose-800">
                <div className="text-2xl font-semibold">Memuat pertanyaan romantis Anda...</div>
                <div className="text-lg text-rose-700 mt-2">Pastikan Anda terhubung ke internet.</div>
            </div>
        );
    }

    return (
        <div className="min-h-screen bg-gradient-to-br from-rose-50 to-amber-50 flex flex-col items-center justify-center p-4 font-inter text-neutral-800">
            <style>
                {`
                @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap');
                @import url('https://fonts.googleapis.com/css2?family=Dancing+Script:wght@400;700&display=swap');

                .font-inter {
                    font-family: 'Inter', sans-serif;
                }
                .font-dancing-script {
                    font-family: 'Dancing Script', cursive;
                }
                .animate-slide-out {
                    animation: slideOut 0.5s forwards;
                }
                .animate-slide-out-left {
                    animation: slideOutLeft 0.5s forwards;
                }
                @keyframes slideOut {
                    from { transform: translateX(0); opacity: 1; }
                    to { transform: translateX(-100%); opacity: 0; }
                }
                @keyframes slideOutLeft {
                    from { transform: translateX(0); opacity: 1; }
                    to { transform: translateX(100%); opacity: 0; }
                }
                .heart-icon {
                    display: inline-block;
                    width: 24px;
                    height: 24px;
                    background-color: #ef4444;
                    clip-path: path('M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z');
                }
                `}
            </style>

            {/* Message Modal */}
            {showMessageModal && (
                <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
                    <div className="bg-white rounded-xl shadow-lg p-6 max-w-sm w-full text-center border-2 border-rose-300">
                        <p className="text-lg font-medium text-rose-800 mb-4">{message}</p>
                        <button
                            onClick={closeMessageModal}
                            className="bg-red-800 text-red-100 px-6 py-2 rounded-lg shadow-md hover:bg-red-900 transition-colors duration-300 transform hover:scale-105"
                        >
                            Oke
                        </button>
                    </div>
                </div>
            )}

            <h1 className="text-5xl md:text-6xl font-bold text-red-800 mb-2 drop-shadow-lg text-center font-dancing-script">
                You Say Hi, I Say Hello!
            </h1>
            <h2 className="text-xl md:text-2xl font-semibold text-rose-700 mb-8 text-center">
                Mari mengenal satu sama lain lebih dalam
            </h2>

            <div className="flex flex-wrap justify-center space-x-2 mb-6">
                <button
                    onClick={() => { setSelectedCategory('all'); setShowFavorites(false); }}
                    className={`px-4 py-2 rounded-full font-semibold transition-all duration-300 shadow-md transform hover:scale-105
                        ${selectedCategory === 'all' && !showFavorites ? 'bg-red-800 text-red-100' : 'bg-rose-200 text-rose-800 hover:bg-rose-300'}`}
                >
                    Semua
                </button>
                <button
                    onClick={() => { setSelectedCategory('light'); setShowFavorites(false); }}
                    className={`px-4 py-2 rounded-full font-semibold transition-all duration-300 shadow-md transform hover:scale-105
                        ${selectedCategory === 'light' && !showFavorites ? 'bg-red-800 text-red-100' : 'bg-rose-200 text-rose-800 hover:bg-rose-300'}`}
                >
                    Ringan
                </button>
                <button
                    onClick={() => { setSelectedCategory('personal'); setShowFavorites(false); }}
                    className={`px-4 py-2 rounded-full font-semibold transition-all duration-300 shadow-md transform hover:scale-105
                        ${selectedCategory === 'personal' && !showFavorites ? 'bg-red-800 text-red-100' : 'bg-rose-200 text-rose-800 hover:bg-rose-300'}`}
                >
                    Pribadi
                </button>
                <button
                    onClick={() => { setSelectedCategory('deep'); setShowFavorites(false); }}
                    className={`px-4 py-2 rounded-full font-semibold transition-all duration-300 shadow-md transform hover:scale-105
                        ${selectedCategory === 'deep' && !showFavorites ? 'bg-red-800 text-red-100' : 'bg-rose-200 text-rose-800 hover:bg-rose-300'}`}
                >
                    Dalam
                </button>
                <button
                    onClick={() => { setShowFavorites(true); setSelectedCategory('all'); }}
                    className={`px-4 py-2 rounded-full font-semibold transition-all duration-300 shadow-md transform hover:scale-105
                        ${showFavorites ? 'bg-red-800 text-red-100' : 'bg-rose-200 text-rose-800 hover:bg-rose-300'}`}
                >
                    Favorit
                </button>
                <button
                    onClick={() => setShowAddQuestionModal(true)}
                    className="px-4 py-2 rounded-full bg-red-800 text-red-100 font-semibold shadow-md transition-all duration-300 transform hover:scale-105"
                >
                    Tambah Pertanyaan
                </button>
            </div>

            {displayedCards.length === 0 && !isLoading ? (
                <div className="bg-rose-100 text-rose-800 p-8 rounded-xl shadow-xl max-w-lg w-full text-center border-2 border-rose-300">
                    <p className="text-xl font-medium mb-4">Belum ada pertanyaan di tampilan ini!</p>
                    <p className="text-md">Coba tambahkan pertanyaan atau beralih ke kategori "Semua".</p>
                </div>
            ) : (
                <div
                    ref={cardRef}
                    className="relative bg-rose-100 text-rose-800 p-8 rounded-xl shadow-xl max-w-lg w-full min-h-[200px] flex flex-col justify-between items-center text-center border-2 border-rose-300 transition-transform duration-300 ease-in-out"
                    onTouchStart={handleTouchStart}
                    onTouchMove={handleTouchMove}
                    onTouchEnd={handleTouchEnd}
                >
                    {currentDisplayedCard ? (
                        <>
                            <p className="text-xl md:text-2xl font-medium mb-6 flex-grow flex items-center justify-center">
                                {currentDisplayedCard.question}
                            </p>

                            {currentDisplayedCard.isCustom && (
                                <button
                                    onClick={() => handleDeleteCard(currentDisplayedCard.id)}
                                    className="absolute bottom-4 right-4 text-red-600 hover:text-red-800 transition-colors duration-300 text-sm"
                                >
                                    Hapus Pertanyaan Kustom
                                </button>
                            )}
                        </>
                    ) : (
                        <p className="text-xl md:text-2xl font-medium">Tidak ada pertanyaan untuk ditampilkan.</p>
                    )}
                </div>
            )}

            {displayedCards.length > 0 && currentDisplayedCard && (
                <div className="flex flex-col items-center mt-4">
                    <div className="flex items-center justify-center space-x-4 mb-4">
                        {/* Favorite Button */}
                        <button
                            onClick={() => handleToggleFavorite(currentDisplayedCard.id, currentDisplayedCard.isFavorite)}
                            className={`p-2 rounded-full shadow-md transition-all duration-300 transform hover:scale-110
                                ${currentDisplayedCard.isFavorite ? 'bg-red-500 text-white' : 'bg-rose-200 text-rose-800 hover:bg-rose-300'}`}
                            aria-label="Toggle favorite"
                        >
                            <svg className="w-4 h-4" fill="currentColor" viewBox="0 0 24 24">
                                <path d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z"/>
                            </svg>
                        </button>
                    </div>
                    <div className="text-lg text-rose-700 mt-2 font-semibold">
                        {`${currentCardIndex + 1} dari ${displayedCards.length}`}
                    </div>
                </div>
            )}

            {displayedCards.length > 0 && (
                <div className="flex flex-col items-center space-y-2 mt-6">
                    <div className="flex space-x-4">
                        <button
                            onClick={handlePrevCard}
                            className="px-6 py-3 rounded-full bg-red-800 text-red-100 font-semibold shadow-md transition-all duration-300 transform hover:scale-105"
                        >
                            Sebelumnya
                        </button>
                        <button
                            onClick={handleNextCard}
                            className="px-6 py-3 rounded-full bg-red-800 text-red-100 font-semibold shadow-md transition-all duration-300 transform hover:scale-105"
                        >
                            Berikutnya
                        </button>
                    </div>
                    <p className="text-sm text-rose-600 text-center">
                        Oper ponsel kepada pasangan bicara jika sudah memilih pertanyaan dan menjawab pada setiap ronde
                    </p>
                    <p className="text-sm text-rose-600 text-center">
                        Tips: percakapan diwajibkan mulai dari light dan transisi ke personal hingga deep
                    </p>
                </div>
            )}

            {/* Add Question Modal */}
            {showAddQuestionModal && (
                <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
                    <div className="bg-white rounded-xl shadow-lg p-6 max-w-md w-full text-center border-2 border-rose-300">
                        <h2 className="text-2xl font-bold text-red-800 mb-4 text-center">Tambahkan Pertanyaan Kustom Anda</h2>
                        <textarea
                            className="w-full p-3 border border-rose-300 rounded-lg mb-4 focus:ring-2 focus:ring-rose-400 outline-none resize-y min-h-[100px]"
                            placeholder="Masukkan pertanyaan romantis Anda di sini..."
                            value={newQuestionText}
                            onChange={(e) => setNewQuestionText(e.target.value)}
                        ></textarea>
                        <div className="flex justify-end space-x-4">
                            <button
                                onClick={() => setShowAddQuestionModal(false)}
                                className="px-6 py-2 rounded-lg bg-rose-200 text-rose-800 font-semibold shadow-md hover:bg-rose-300 transition-colors duration-300 transform hover:scale-105"
                            >
                                Batal
                            </button>
                            <button
                                onClick={handleAddQuestion}
                                className="px-6 py-2 rounded-lg bg-red-800 text-red-100 font-semibold shadow-md hover:bg-red-900 transition-colors duration-300 transform hover:scale-105"
                            >
                                Tambahkan Pertanyaan
                            </button>
                        </div>
                    </div>
                </div>
            )}
        </div>
    );
}

export default App;
