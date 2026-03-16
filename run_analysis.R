###########################################################
############################
# Download dataset
############################

if (!file.exists("data")) {
  dir.create("data")
}

file_url <- "https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip"
zip_path <- "./data/UCI_HAR_Dataset.zip"
data_path <- "./data/UCI HAR Dataset"

if (!file.exists(zip_path)) {
  download.file(file_url, destfile = zip_path, method = "auto")
}

if (!file.exists(data_path)) {
  unzip(zipfile = zip_path, exdir = "./data")
}


############################
# Read all files
# Training data
x_train <- read.table("./data/UCI HAR Dataset/train/X_train.txt")
y_train <- read.table("./data/UCI HAR Dataset/train/y_train.txt")
subject_train <- read.table("./data/UCI HAR Dataset/train/subject_train.txt")

# Test data
x_test <- read.table("./data/UCI HAR Dataset/test/X_test.txt")
y_test <- read.table("./data/UCI HAR Dataset/test/y_test.txt")
subject_test <- read.table("./data/UCI HAR Dataset/test/subject_test.txt")

# Metadata
features <- read.table("./data/UCI HAR Dataset/features.txt", stringsAsFactors = FALSE)
activity_labels <- read.table("./data/UCI HAR Dataset/activity_labels.txt", stringsAsFactors = FALSE)


############################
# column names
colnames(x_train) <- features[, 2]
colnames(y_train) <- "activityId"
colnames(subject_train) <- "subjectId"

colnames(x_test) <- features[, 2]
colnames(y_test) <- "activityId"
colnames(subject_test) <- "subjectId"

colnames(activity_labels) <- c("activityId", "activityName")


############################
# Merge training and test sets

train_data <- cbind(subject_train, y_train, x_train)
test_data  <- cbind(subject_test, y_test, x_test)

merged_data <- rbind(train_data, test_data)

##### Extract 
# Keep subjectId, activityId, and only variables containing mean() or std()
selected_columns <- grepl("subjectId|activityId|mean\\(\\)|std\\(\\)", colnames(merged_data))

mean_std_data <- merged_data[, selected_columns]
mean_std_data <- merge(mean_std_data, activity_labels, by = "activityId")
clean_names <- colnames(mean_std_data)

clean_names <- gsub("^t", "time", clean_names)
clean_names <- gsub("^f", "frequency", clean_names)
clean_names <- gsub("Acc", "Accelerometer", clean_names)
clean_names <- gsub("Gyro", "Gyroscope", clean_names)
clean_names <- gsub("Mag", "Magnitude", clean_names)
clean_names <- gsub("BodyBody", "Body", clean_names)
colnames(mean_std_data) <- clean_names
tidy_data <- aggregate(. ~ subjectId + activityId + activityName,
                       data = mean_std_data,
                       FUN = mean)

tidy_data <- tidy_data[order(tidy_data$subjectId, tidy_data$activityId), ]

write.table(tidy_data, "tidy_data.txt", row.names = FALSE)
