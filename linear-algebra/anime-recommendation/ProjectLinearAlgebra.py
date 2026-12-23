import pandas as pd
import numpy as np
# 2.1 Matric definition
# Read the ratings dataset
ratings = pd.read_csv("rating.csv")

# Remove rows where rating is -1 (means no real rating)
ratings = ratings[ratings["rating"] != -1]

# Get unique user IDs and anime IDs
user_ids = ratings["user_id"].unique()
anime_ids = ratings["anime_id"].unique()

# Create mapping from user_id to row index
user_to_index = {}
for i, u in enumerate(user_ids):
    user_to_index[u] = i

# Create mapping from anime_id to column index
anime_to_index = {}
for j, a in enumerate(anime_ids):
    anime_to_index[a] = j

# Create empty rating matrix R (users x items)
R = np.zeros((len(user_ids), len(anime_ids)))

# Fill the matrix using the mappings
for _, row in ratings.iterrows():
    u_id = row["user_id"]
    a_id = row["anime_id"]
    r    = row["rating"]

    # Convert real IDs to matrix indices
    u_index = user_to_index[u_id]
    a_index = anime_to_index[a_id]

    # Put rating in correct position
    R[u_index, a_index] = r

print("R shape:", R.shape)
print("Example R[0, 0]:", R[0, 0])

# 2.2 Create matrix R (users x items)
R = np.zeros((len(user_ids), len(anime_ids)))

# Fill the matrix using the mappings
for _, row in ratings.iterrows():
    u_id = row["user_id"]
    a_id = row["anime_id"]
    r    = row["rating"]

    # Convert real IDs to matrix indices
    u_index = user_to_index[u_id]
    a_index = anime_to_index[a_id]

    # Put rating in correct position
    R[u_index, a_index] = r
    
# 2.3 sparsity

# Count non-zero entries in R
non_zero = np.count_nonzero(R)

# Total number of entries in R
total_entries = R.shape[0] * R.shape[1]

# Compute sparsity value
sparsity = 1 - (non_zero / total_entries)

print("Number of non-zero entries:", non_zero)
print("Total entries:", total_entries)
print("Sparsity of R:", sparsity)


# Keep only first 3000 users and first 5000 items
R = R[:3000, :5000]

print("New shape of R:", R.shape)

# 3 init P and Q

K = 10

U, M = R.shape

P = 0.01 * np.random.rand(U, K)
Q = 0.01 * np.random.rand(M, K)

R_hat = P @ Q.T

print("R shape:", R.shape)
print("P shape:", P.shape)
print("Q shape:", Q.shape)
print("R_hat shape:", R_hat.shape)


# 4 split for training

np.random.seed(42)

R_train = R.copy()

nonzero_idx = np.argwhere(R_train != 0)
num_val = int(0.10 * len(nonzero_idx))

val_rows = np.random.choice(len(nonzero_idx), size=num_val, replace=False)

val_idx = nonzero_idx[val_rows]
val_u = val_idx[:, 0]
val_m = val_idx[:, 1]
val_r = R_train[val_u, val_m].copy()

R_train[val_u, val_m] = 0

validation = list(zip(val_u.tolist(), val_m.tolist(), val_r.tolist()))

print("Non-zero ratings:", len(nonzero_idx))
print("Validation size:", len(validation))
print("R_train non-zero after split:", np.count_nonzero(R_train))
print("Example validation entry:", validation[0])

# 5 gradient descent matrix factorization

alpha = 0.0005
epochs = 20
lam = 0.02

train_losses = []
val_losses = []

train_idx = np.argwhere(R_train != 0)

for epoch in range(epochs):

    # Gradient updates 
    for u, m in train_idx:
        r_um = R_train[u, m]
        pred = P[u, :] @ Q[m, :].T
        e = r_um - pred

        for k in range(K):
            p_old = P[u, k]

            P[u, k] += alpha * (2 * e * Q[m, k] - 2 * lam * P[u, k])
            Q[m, k] += alpha * (2 * e * p_old   - 2 * lam * Q[m, k])

    # Compute training loss 
    train_loss = 0.0
    for u, m in train_idx:
        r_um = R_train[u, m]
        pred = P[u, :] @ Q[m, :].T
        train_loss += (r_um - pred) ** 2

    train_losses.append(train_loss)

    #Compute validation loss
    val_loss = 0.0
    for (u, m, r_um) in validation:
        pred = P[u, :] @ Q[m, :].T
        val_loss += (r_um - pred) ** 2

    val_losses.append(val_loss)

    print(f"Epoch {epoch+1}/{epochs} - Train Loss: {train_loss:.2f} - Val Loss: {val_loss:.2f}")
# plot training 

import matplotlib.pyplot as plt

plt.figure(figsize=(8, 5))

plt.plot(range(1, epochs + 1), train_losses, label="Train Loss")
plt.plot(range(1, epochs + 1), val_losses, label="Validation Loss")

plt.xlabel("Epoch")
plt.ylabel("Loss")
plt.title("Training and Validation Loss over Epochs")
plt.legend()

plt.grid(True)

plt.savefig("loss_plot.png", dpi=300)
plt.show()



# 6 biased matrix factorization

alpha = 0.0005
epochs = 20
lam = 0.02

U, M = R.shape

# initialize latent matrices (small random values)
P_b = 0.001 * np.random.rand(U, K)
Q_b = 0.001 * np.random.rand(M, K)

# initialize bias terms
bu = np.zeros(U)
bm = np.zeros(M)

# compute global mean from training data only
mu = R_train[R_train != 0].mean()
print("mu:", mu)

train_losses_b = []
val_losses_b = []

train_idx = np.argwhere(R_train != 0)

for epoch in range(epochs):

    for u, m in train_idx:
        r_um = R_train[u, m]

        pred = mu + bu[u] + bm[m] + P_b[u, :] @ Q_b[m, :].T
        e = r_um - pred

        # update biases
        bu[u] += alpha * (e - lam * bu[u])
        bm[m] += alpha * (e - lam * bm[m])

        # update latent vectors
        for k in range(K):
            p_old = P_b[u, k]

            P_b[u, k] += alpha * (e * Q_b[m, k] - lam * P_b[u, k])
            Q_b[m, k] += alpha * (e * p_old     - lam * Q_b[m, k])

    # compute train loss
    train_loss = 0.0
    for u, m in train_idx:
        r_um = R_train[u, m]
        pred = mu + bu[u] + bm[m] + P_b[u, :] @ Q_b[m, :].T
        train_loss += (r_um - pred) ** 2

    train_losses_b.append(train_loss)

    # compute validation loss
    val_loss = 0.0
    for (u, m, r_um) in validation:
        pred = mu + bu[u] + bm[m] + P_b[u, :] @ Q_b[m, :].T
        val_loss += (r_um - pred) ** 2

    val_losses_b.append(val_loss)

    print(f"[BMF] Epoch {epoch+1}/{epochs} - Train Loss: {train_loss:.2f} - Val Loss: {val_loss:.2f}")
 
# Plot BMF

import matplotlib.pyplot as plt

plt.figure(figsize=(8,5))

plt.plot(range(1, epochs + 1), train_losses_b, label="BMF Train")
plt.plot(range(1, epochs + 1), val_losses_b, label="BMF Validation")

plt.xlabel("Epoch")
plt.ylabel("Loss")
plt.title("BMF Training and Validation Loss")
plt.legend()
plt.grid(True)

plt.savefig("bmf_loss_plot.png", dpi=300)
plt.show()


# compare MF and BMF

import matplotlib.pyplot as plt

plt.figure(figsize=(8,5))

plt.plot(train_losses, label="MF Train")
plt.plot(val_losses, label="MF Validation")

plt.plot(train_losses_b, label="BMF Train")
plt.plot(val_losses_b, label="BMF Validation")

plt.xlabel("Epoch")
plt.ylabel("Loss")
plt.title("MF vs Biased MF Comparison")
plt.legend()
plt.grid(True)

plt.savefig("mf_vs_bmf.png", dpi=300)
plt.show()


# 7 recommendation for user_id = 1

import pandas as pd
import numpy as np

# load anime information
anime = pd.read_csv("anime.csv")

# get matrix index of user_id = 1
user_real_id = 1
u_index = user_to_index[user_real_id]

# compute predicted ratings for all items
pred_ratings = mu + bu[u_index] + bm + P_b[u_index, :] @ Q_b.T

# find items not rated by user (where original R is zero)
not_rated = np.where(R[u_index, :] == 0)[0]

# predicted scores for unseen items
unseen_scores = pred_ratings[not_rated]

# get top 6 indices
top6_idx = not_rated[np.argsort(unseen_scores)[-6:]][::-1]

# report recommendations
recommendations = []

for idx in top6_idx:
    anime_id = anime_ids[idx]
    info = anime[anime["anime_id"] == anime_id].iloc[0]
    
    name = info["name"]
    genre = info["genre"]
    score = pred_ratings[idx]
    
    recommendations.append((name, genre, score))

for i, (name, genre, score) in enumerate(recommendations, 1):
    print(f"{i}. {name}")
    print(f"   Genre: {genre}")
    print(f"   Predicted Rating: {score:.3f}\n")

# 8 PCA on latent matrices (k = 3)

from sklearn.decomposition import PCA

k_new = 3

# apply PCA on P_b
pca_P = PCA(n_components=k_new)
P_pca = pca_P.fit_transform(P_b)

# apply PCA on Q_b
pca_Q = PCA(n_components=k_new)
Q_pca = pca_Q.fit_transform(Q_b)

print("Original P shape:", P_b.shape)
print("Reduced P shape:", P_pca.shape)
print("Original Q shape:", Q_b.shape)
print("Reduced Q shape:", Q_pca.shape)

# compute validation loss after PCA

val_loss_pca = 0.0

for (u, m, r_um) in validation:
    pred = mu + bu[u] + bm[m] + P_pca[u, :] @ Q_pca[m, :].T
    val_loss_pca += (r_um - pred) ** 2

print("Validation Loss before PCA:", val_losses_b[-1])
print("Validation Loss after PCA:", val_loss_pca)


# 9 similarity

import numpy as np

# compute cosine similarity between two vectors
def cosine_similarity(a, b):
    return np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b))

# compute euclidean distance between two vectors
def euclidean_distance(a, b):
    return np.linalg.norm(a - b)


# find 5 most similar users to user_id = 1

user_real_id = 1
u_index = user_to_index[user_real_id]

target_user_vec = P_b[u_index]

cosine_scores = []
euclidean_scores = []

for i in range(P_b.shape[0]):
    if i == u_index:
        continue
    
    vec = P_b[i]
    
    cos_sim = cosine_similarity(target_user_vec, vec)
    dist = euclidean_distance(target_user_vec, vec)
    
    cosine_scores.append((i, cos_sim))
    euclidean_scores.append((i, dist))

top5_cos_users = sorted(cosine_scores, key=lambda x: x[1], reverse=True)[:5]
top5_euc_users = sorted(euclidean_scores, key=lambda x: x[1])[:5]

print("Top 5 similar users (Cosine):")
for idx, score in top5_cos_users:
    print(f"user_id: {user_ids[idx]}  similarity: {score:.4f}")

print("\nTop 5 similar users (Euclidean):")
for idx, dist in top5_euc_users:
    print(f"user_id: {user_ids[idx]}  distance: {dist:.4f}")


# find 5 most similar movies to movie_id = 5114

movie_real_id = 5114

if movie_real_id in anime_to_index:
    
    m_index = anime_to_index[movie_real_id]
    target_movie_vec = Q_b[m_index]
    
    cosine_scores_movies = []
    euclidean_scores_movies = []
    
    for i in range(Q_b.shape[0]):
        if i == m_index:
            continue
        
        vec = Q_b[i]
        
        cos_sim = cosine_similarity(target_movie_vec, vec)
        dist = euclidean_distance(target_movie_vec, vec)
        
        cosine_scores_movies.append((i, cos_sim))
        euclidean_scores_movies.append((i, dist))
    
    top5_cos_movies = sorted(cosine_scores_movies, key=lambda x: x[1], reverse=True)[:5]
    top5_euc_movies = sorted(euclidean_scores_movies, key=lambda x: x[1])[:5]
    
    print("\nTop 5 similar movies (Cosine):")
    for idx, score in top5_cos_movies:
        print(f"movie_id: {anime_ids[idx]}  similarity: {score:.4f}")
    
    print("\nTop 5 similar movies (Euclidean):")
    for idx, dist in top5_euc_movies:
        print(f"movie_id: {anime_ids[idx]}  distance: {dist:.4f}")

else:
    print("movie_id 5114 is not in the reduced matrix.")

# load anime information
anime = pd.read_csv("anime.csv")

# show name and genre for cosine similar movies
print("\nCosine Similar Movies (with name and genre):")
for idx, score in top5_cos_movies:
    movie_id = anime_ids[idx]
    info = anime[anime["anime_id"] == movie_id].iloc[0]
    print(f"{info['name']} | Genre: {info['genre']} | Cosine: {score:.4f}")

# show name and genre for euclidean similar movies
print("\nEuclidean Similar Movies (with name and genre):")
for idx, dist in top5_euc_movies:
    movie_id = anime_ids[idx]
    info = anime[anime["anime_id"] == movie_id].iloc[0]
    print(f"{info['name']} | Genre: {info['genre']} | Distance: {dist:.4f}")
