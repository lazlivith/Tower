// Script pour créer les utilisateurs de test dans Firebase
// À exécuter dans la console Firebase Functions ou via Node.js

const admin = require('firebase-admin');

// Initialiser Firebase Admin SDK
// Assurez-vous d'avoir configuré votre service account key
admin.initializeApp({
  credential: admin.credential.cert('./serviceAccountKey.json'), // Téléchargez depuis Firebase Console
  projectId: 'classeapp-243ac'
});

const db = admin.firestore();
const auth = admin.auth();

// Fonction pour créer un utilisateur et son document Firestore
async function createTestUser(email, password, role, name) {
  try {
    // Créer l'utilisateur dans Firebase Auth
    const userRecord = await auth.createUser({
      email: email,
      password: password,
      displayName: name,
      emailVerified: true,
    });

    console.log(`Utilisateur créé: ${userRecord.uid} - ${email}`);

    // Créer le document Firestore
    await db.collection('users').doc(userRecord.uid).set({
      email: email,
      name: name,
      role: role,
      hasAccess: true,
      assignedCourses: role === 'instructor' ? ['course1', 'course2'] : [],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      profilePic: null,
    });

    console.log(`Document Firestore créé pour ${email}`);
    return userRecord;

  } catch (error) {
    console.error(`Erreur pour ${email}:`, error);
    throw error;
  }
}

// Fonction principale pour créer tous les utilisateurs de test
async function createAllTestUsers() {
  try {
    console.log('Création des utilisateurs de test...');

    // Administrateur
    await createTestUser('admin@tower.com', 'admin123', 'admin', 'Administrateur Tower');

    // Instructeur
    await createTestUser('prof@tower.com', 'prof123', 'instructor', 'Professeur Tower');

    // Étudiant
    await createTestUser('student@tower.com', 'student123', 'student', 'Étudiant Tower');

    console.log('Tous les utilisateurs de test ont été créés avec succès!');

  } catch (error) {
    console.error('Erreur lors de la création des utilisateurs:', error);
  }
}

// Exécuter la fonction
createAllTestUsers();
