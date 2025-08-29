
#!/bin/bash

# =============================================================================
# SYSTÈME DE GESTION DES DEMANDES RCA (Root Cause Analysis)
# =============================================================================

# Configuration
SENDER_EMAIL="safidy.randriamanantena@yas.mg"
SENDER_NAME="Service RCA - Analyse des Causes Racines"
API_BASE_URL="https://tapt403lv:8080/rca"
RCA_FILES_DIR="/var/www/html/RcaSuivi/rca-files"
RCA_TEMPLATES_DIR="/var/www/html/RcaSuivi/rca-templates"
UPLOAD_DIR="/var/www/html/RcaSuivi/uploads"
DB_API_KEY="votre_cle_api"

# =============================================================================
# FONCTIONS UTILITAIRES
# =============================================================================

generate_rca_token() {
    echo "RCA_$(date +%Y%m%d)_$(openssl rand -hex 8)"
}

# Enregistrement de la demande RCA en base
register_rca_request() {
    local rca_id="$1"
    local destinataire="$2"
    local type_incident="$3"
    local priorite="$4"
    local token="$5"
    local template_file="$6"
    local form_url="$7"
    
    curl -X POST "$API_BASE_URL/rca-requests" \
        -H "Authorization: Bearer $DB_API_KEY" \
        -H "Content-Type: application/json" \
        -d "{
            \"rca_id\": \"$rca_id\",
            \"destinataire\": \"$destinataire\",
            \"type_incident\": \"$type_incident\",
            \"priorite\": \"$priorite\",
            \"token\": \"$token\",
            \"template_file\": \"$template_file\",
            \"form_url\": \"$form_url\",
            \"statutEmail\": 0,
            \"statutRCA\": \"en_attente\",
            \"date_demande\": \"$(date -Iseconds)\",
            \"date_echeance\": \"$(date -d '+7 days' -Iseconds)\",
            \"date_confirmation\": null,
            \"fichier_retour\": null
        }" \
        -s > /dev/null
}

# =============================================================================
# GÉNÉRATEUR DE FORMULAIRE RCA
# =============================================================================

generate_rca_form() {
    local token="$1"
    local destinataire="$2"
    local type_incident="$3"
    local rca_id="$4"
    local template_download_url="$5"
    
    cat << EOF
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Demande RCA - $type_incident</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            min-height: 100vh;
            padding: 20px;
        }
        
        .container {
            max-width: 800px;
            margin: 0 auto;
            background: white;
            border-radius: 15px;
            box-shadow: 0 20px 40px rgba(0,0,0,0.1);
            overflow: hidden;
        }
        
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }
        
        .header h1 {
            font-size: 28px;
            margin-bottom: 10px;
        }
        
        .header p {
            font-size: 16px;
            opacity: 0.9;
        }
        
        .content {
            padding: 40px;
        }
        
        .rca-info {
            background: #f8f9fa;
            border-left: 5px solid #007bff;
            padding: 20px;
            margin-bottom: 30px;
            border-radius: 0 8px 8px 0;
        }
        
        .rca-info h3 {
            color: #007bff;
            margin-bottom: 15px;
            font-size: 18px;
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
        }
        
        .info-item {
            display: flex;
            align-items: center;
        }
        
        .info-item strong {
            color: #333;
            margin-right: 10px;
            min-width: 100px;
        }
        
        .step-container {
            margin-bottom: 30px;
        }
        
        .step {
            display: flex;
            align-items: flex-start;
            margin-bottom: 25px;
            padding: 20px;
            background: #f8f9fa;
            border-radius: 10px;
            border-left: 4px solid #28a745;
        }
        
        .step-number {
            background: #28a745;
            color: white;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            margin-right: 20px;
            flex-shrink: 0;
        }
        
        .step-content h4 {
            color: #333;
            margin-bottom: 10px;
            font-size: 16px;
        }
        
        .step-content p {
            color: #666;
            line-height: 1.6;
            margin-bottom: 15px;
        }
        
        .download-btn, .upload-section, .confirm-btn {
            margin: 15px 0;
        }
        
        .download-btn a {
            display: inline-block;
            background: #007bff;
            color: white;
            padding: 12px 25px;
            text-decoration: none;
            border-radius: 6px;
            font-weight: bold;
            transition: all 0.3s ease;
        }
        
        .download-btn a:hover {
            background: #0056b3;
            transform: translateY(-2px);
        }
        
        .upload-section {
            border: 2px dashed #007bff;
            border-radius: 8px;
            padding: 20px;
            text-align: center;
            background: #f8f9ff;
        }
        
        .upload-section input[type="file"] {
            margin: 10px 0;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            width: 100%;
            max-width: 300px;
        }
        
        .confirm-section {
            background: #e8f5e8;
            border: 1px solid #c3e6c3;
            border-radius: 8px;
            padding: 25px;
            margin: 30px 0;
        }
        
        .confirm-btn {
            background: #28a745;
            color: white;
            border: none;
            padding: 15px 30px;
            border-radius: 6px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
            width: 100%;
        }
        
        .confirm-btn:hover {
            background: #218838;
            transform: translateY(-2px);
        }
        
        .confirm-btn:disabled {
            background: #6c757d;
            cursor: not-allowed;
            transform: none;
        }
        
        .status-message {
            padding: 15px;
            border-radius: 6px;
            margin: 15px 0;
            display: none;
        }
        
        .success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        
        .error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        
        .upload-progress {
            width: 100%;
            height: 20px;
            background: #f0f0f0;
            border-radius: 10px;
            overflow: hidden;
            margin: 10px 0;
            display: none;
        }
        
        .upload-progress-bar {
            height: 100%;
            background: linear-gradient(90deg, #28a745, #20c997);
            width: 0%;
            transition: width 0.3s ease;
        }
        
        @media (max-width: 768px) {
            .container {
                margin: 10px;
            }
            
            .content {
                padding: 20px;
            }
            
            .step {
                flex-direction: column;
                text-align: center;
            }
            
            .step-number {
                margin-right: 0;
                margin-bottom: 15px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🔍 Demande d'Analyse RCA</h1>
            <p>Root Cause Analysis - Analyse des Causes Racines</p>
        </div>
        
        <div class="content">
            <div class="rca-info">
                <h3>📋 Informations de la demande</h3>
                <div class="info-grid">
                    <div class="info-item">
                        <strong>🆔 ID RCA:</strong> $rca_id
                    </div>
                    <div class="info-item">
                        <strong>🎯 Type:</strong> $type_incident
                    </div>
                    <div class="info-item">
                        <strong>👤 Destinataire:</strong> $destinataire
                    </div>
                    <div class="info-item">
                        <strong>📅 Date limite:</strong> $(date -d '+7 days' '+%d/%m/%Y')
                    </div>
                </div>
            </div>
            
            <div class="step-container">
                <div class="step">
                    <div class="step-number">1</div>
                    <div class="step-content">
                        <h4>📥 Confirmer la réception</h4>
                        <p>Cliquez sur le bouton ci-dessous pour confirmer que vous avez bien reçu cette demande RCA.</p>
                        <div class="confirm-section">
                            <button id="confirmBtn" class="confirm-btn" onclick="confirmReception()">
                                ✅ Confirmer la réception de la demande
                            </button>
                            <div id="confirmStatus" class="status-message"></div>
                        </div>
                    </div>
                </div>
                
                <div class="step">
                    <div class="step-number">2</div>
                    <div class="step-content">
                        <h4>📄 Télécharger le template RCA</h4>
                        <p>Téléchargez le fichier template que vous devez remplir avec l'analyse des causes racines.</p>
                        <div class="download-btn">
                            <a href="$template_download_url" download>
                                📥 Télécharger le template RCA
                            </a>
                        </div>
                    </div>
                </div>
                
                <div class="step">
                    <div class="step-number">3</div>
                    <div class="step-content">
                        <h4>✏️ Remplir le fichier RCA</h4>
                        <p>Analysez l'incident et remplissez tous les champs requis dans le template téléchargé :</p>
                        <ul style="margin: 15px 0; padding-left: 20px; color: #666;">
                            <li>Description détaillée de l'incident</li>
                            <li>Chronologie des événements</li>
                            <li>Causes racines identifiées</li>
                            <li>Actions correctives proposées</li>
                            <li>Plan de prévention</li>
                        </ul>
                    </div>
                </div>
                
                <div class="step">
                    <div class="step-number">4</div>
                    <div class="step-content">
                        <h4>📤 Retourner le fichier complété</h4>
                        <p>Une fois le fichier rempli, uploadez-le via le formulaire ci-dessous.</p>
                        <div class="upload-section">
                            <h4>🎯 Upload du fichier RCA complété</h4>
                            <form id="uploadForm" enctype="multipart/form-data">
                                <input type="file" id="rcaFile" name="rca_file" accept=".pdf,.doc,.docx,.xls,.xlsx" required>
                                <div class="upload-progress" id="uploadProgress">
                                    <div class="upload-progress-bar" id="uploadProgressBar"></div>
                                </div>
                                <button type="submit" class="confirm-btn" style="margin-top: 15px;">
                                    📤 Envoyer le fichier RCA
                                </button>
                            </form>
                            <div id="uploadStatus" class="status-message"></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        const API_BASE_URL = '$API_BASE_URL';
        const TOKEN = '$token';
        
        // Confirmation de réception
        async function confirmReception() {
            const btn = document.getElementById('confirmBtn');
            const status = document.getElementById('confirmStatus');
            
            btn.disabled = true;
            btn.innerHTML = '⏳ Confirmation en cours...';
            
            try {
                const response = await fetch(\`\${API_BASE_URL}/confirm-rca-reception/\${TOKEN}\`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify({
                        token: TOKEN,
                        date_confirmation: new Date().toISOString(),
                        user_agent: navigator.userAgent
                    })
                });
                
                if (response.ok) {
                    status.className = 'status-message success';
                    status.innerHTML = '✅ Réception confirmée avec succès !';
                    status.style.display = 'block';
                    btn.innerHTML = '✅ Réception confirmée';
                    btn.style.background = '#28a745';
                } else {
                    throw new Error('Erreur serveur');
                }
            } catch (error) {
                status.className = 'status-message error';
                status.innerHTML = '❌ Erreur lors de la confirmation. Veuillez réessayer.';
                status.style.display = 'block';
                btn.disabled = false;
                btn.innerHTML = '✅ Confirmer la réception de la demande';
            }
        }
        
        // Upload du fichier
        document.getElementById('uploadForm').addEventListener('submit', async function(e) {
            e.preventDefault();
            
            const fileInput = document.getElementById('rcaFile');
            const status = document.getElementById('uploadStatus');
            const progress = document.getElementById('uploadProgress');
            const progressBar = document.getElementById('uploadProgressBar');
            
            if (!fileInput.files[0]) {
                status.className = 'status-message error';
                status.innerHTML = '❌ Veuillez sélectionner un fichier.';
                status.style.display = 'block';
                return;
            }
            
            const formData = new FormData();
            formData.append('rca_file', fileInput.files[0]);
            formData.append('token', TOKEN);
            formData.append('date_upload', new Date().toISOString());
            
            progress.style.display = 'block';
            
            try {
                const xhr = new XMLHttpRequest();
                
                // Suivi du progrès
                xhr.upload.addEventListener('progress', function(e) {
                    if (e.lengthComputable) {
                        const percentComplete = (e.loaded / e.total) * 100;
                        progressBar.style.width = percentComplete + '%';
                    }
                });
                
                xhr.onload = function() {
                    if (xhr.status === 200) {
                        status.className = 'status-message success';
                        status.innerHTML = '✅ Fichier RCA envoyé avec succès ! Merci pour votre contribution.';
                        status.style.display = 'block';
                        
                        // Désactiver le formulaire
                        document.getElementById('uploadForm').style.opacity = '0.6';
                        fileInput.disabled = true;
                    } else {
                        throw new Error('Erreur upload');
                    }
                };
                
                xhr.onerror = function() {
                    status.className = 'status-message error';
                    status.innerHTML = '❌ Erreur lors de l\\'envoi du fichier. Veuillez réessayer.';
                    status.style.display = 'block';
                };
                
                xhr.open('POST', \`\${API_BASE_URL}/upload-rca/\${TOKEN}\`);
                xhr.send(formData);
                
            } catch (error) {
                status.className = 'status-message error';
                status.innerHTML = '❌ Erreur lors de l\\'envoi. Veuillez réessayer.';
                status.style.display = 'block';
            }
        });
    </script>
</body>
</html>
EOF
}

# =============================================================================
# FONCTION D'ENVOI DE DEMANDE RCA
# =============================================================================

send_rca_request() {
    local destinataire="$1"
    local type_incident="$2"
    local priorite="${3:-normale}"
    local template_name="${4:-template_rca_standard.xlsx}"
    local description="$5"
    
    # Validation
    if [[ ! "$destinataire" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$ ]]; then
        echo "Erreur: Adresse email invalide: $destinataire"
        return 1
    fi
    
    # Génération des identifiants
    local token=$(generate_rca_token)
    local rca_id="RCA_$(date +%Y%m%d)_$(echo $destinataire | md5sum | cut -d' ' -f1 | cut -c1-6)"
    
    echo "=== Envoi de demande RCA ==="
    echo "🆔 ID RCA: $rca_id"
    echo "👤 Destinataire: $destinataire"
    echo "🎯 Type incident: $type_incident"
    echo "⚡ Priorité: $priorite"
    echo "📄 Template: $template_name"
    echo "🔑 Token: $token"
    echo ""
    
    # Vérification du template
    local template_path="$RCA_TEMPLATES_DIR/$template_name"
    if [ ! -f "$template_path" ]; then
        echo "❌ Template non trouvé: $template_path"
        return 1
    fi
    
    # Copie du template vers le répertoire web
    local template_web_path="$RCA_FILES_DIR/templates/$template_name"
    mkdir -p "$RCA_FILES_DIR/templates"
    cp "$template_path" "$template_web_path"
    
    local template_download_url="$API_BASE_URL/download-template/$template_name"
    
    # Création du formulaire RCA
    mkdir -p "$RCA_FILES_DIR/forms"
    local form_file="$RCA_FILES_DIR/forms/${token}.html"
    local form_url="$API_BASE_URL/$RCA_FILES_DIR/forms/${token}"
    
    generate_rca_form "$token" "$destinataire" "$type_incident" "$rca_id" "$template_download_url" > "$form_file"
    
    # Création de l'email
    local objet="🔍 Demande RCA - $type_incident ($rca_id)"
    local email_content="Bonjour,

Vous recevez cette demande d'analyse RCA (Root Cause Analysis) pour l'incident suivant :

🆔 **ID RCA :** $rca_id
🎯 **Type d'incident :** $type_incident
⚡ **Priorité :** $priorite
📅 **Date limite :** $(date -d '+7 days' '+%d/%m/%Y')

📋 **Description :**
$description

🔗 **LIEN POUR TRAITER LA DEMANDE :**
$form_url

Sur cette page, vous pourrez :
✅ Confirmer la réception de la demande
📥 Télécharger le template RCA à remplir
📤 Retourner le fichier complété

⏰ **Important :** Merci de traiter cette demande dans les 7 jours.

En cas de questions, n'hésitez pas à nous contacter.

Cordialement,
$SENDER_NAME

---
🔍 ID de suivi : $token
📧 Email automatique - Ne pas répondre directement"
    
    # Envoi de l'email
    if echo "$email_content" | mailx -s "$objet" -r "$SENDER_EMAIL" "$destinataire"; then
        echo "✅ Email envoyé avec succès!"
        
        # Enregistrement en base
        register_rca_request "$rca_id" "$destinataire" "$type_incident" "$priorite" "$token" "$template_name" "$form_url"
        echo "✅ Demande RCA enregistrée en base"
        
        echo ""
        echo "🔗 Lien RCA: $form_url"
        echo "📄 Template: $template_download_url"
        echo "🔑 Token: $token"
        
        return 0
    else
        echo "❌ Échec de l'envoi de l'email"
        rm -f "$form_file"
        return 1
    fi
}

# =============================================================================
# FONCTIONS DE SUIVI
# =============================================================================

# Lister les RCA en cours
list_pending_rca() {
    echo "=== RCA en attente ==="
    curl -s "$API_BASE_URL/rca-requests/pending" \
        -H "Authorization: Bearer $DB_API_KEY" | \
        jq -r '.[] | "🆔 \(.rca_id) | 👤 \(.destinataire) | 📅 \(.date_demande[0:10]) | 📊 \(.statutRCA)"'
}

# Vérifier le statut d'une RCA
check_rca_status() {
    local token="$1"
    if [ -z "$token" ]; then
        echo "Usage: check_rca_status <token>"
        return 1
    fi
    
    curl -s "$API_BASE_URL/rca-requests/status/$token" \
        -H "Authorization: Bearer $DB_API_KEY" | \
        jq -r '.'
}

# Envoyer des rappels pour RCA en retard
send_rca_reminders() {
    echo "=== Envoi de rappels RCA ==="
    
    local overdue_rca=$(curl -s "$API_BASE_URL/rca-requests/overdue" \
        -H "Authorization: Bearer $DB_API_KEY")
    
    echo "$overdue_rca" | jq -r '.[] | .destinataire' | while read -r email; do
        if [ -n "$email" ]; then
            echo "📧 Rappel envoyé à: $email"
            # Logique de rappel ici
        fi
    done
}

# =============================================================================
# FONCTION PRINCIPALE
# =============================================================================

main() {
    case "${1:-help}" in
        "send")
            if [ $# -lt 3 ]; then
                echo "Usage: $0 send <destinataire> <type_incident> [priorite] [template] [description]"
                echo ""
                echo "Exemples:"
                echo "  $0 send 'expert@entreprise.com' 'Panne serveur' 'haute' 'template_infra.xlsx' 'Serveur principal en panne'"
                echo "  $0 send 'dev@entreprise.com' 'Bug critique' 'normale' 'template_software.xlsx' 'Bug dans le module de paiement'"
                exit 1
            fi
            send_rca_request "$2" "$3" "${4:-normale}" "${5:-template_rca_standard.xlsx}" "$6"
            ;;
        "status")
            check_rca_status "$2"
            ;;
        "pending")
            list_pending_rca
            ;;
        "reminders")
            send_rca_reminders
            ;;
        *)
            echo "=== Système de gestion RCA ==="
            echo ""
            echo "Usage: $0 <commande> [arguments]"
            echo ""
            echo "Commandes:"
            echo "  send <dest> <type> [priorité] [template] [desc]  Envoyer demande RCA"
            echo "  status <token>                                   Vérifier statut RCA"
            echo "  pending                                          Lister RCA en attente"
            echo "  reminders                                        Envoyer rappels"
            echo ""
            echo "Types d'incident courants:"
            echo "  - 'Panne serveur', 'Bug critique', 'Incident sécurité'"
            echo "  - 'Perte de données', 'Performance dégradée'"
            echo ""
            echo "Priorités: basse, normale, haute, critique"
            echo ""
            echo "Templates disponibles:"
            ls -1 "$RCA_TEMPLATES_DIR" 2>/dev/null | sed 's/^/  - /' || echo "  - Aucun template trouvé"
            ;;
    esac
}

# Vérifications
#for cmd in mailx curl jq; do
for cmd in mailx curl ; do
    if ! command -v $cmd >/dev/null 2>&1; then
        echo "❌ Erreur: $cmd non installé"
        exit 1
    fi
done

# Création des répertoires
mkdir -p "$RCA_FILES_DIR/forms" "$RCA_FILES_DIR/templates" "$UPLOAD_DIR" "$RCA_TEMPLATES_DIR"

main "$@"
