using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ZoozyApi.Migrations
{
    /// <inheritdoc />
    public partial class InitialCreate : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // FirebaseSyncLogs tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'FirebaseSyncLogs')
                BEGIN
                    CREATE TABLE [FirebaseSyncLogs] (
                        [Id] uniqueidentifier NOT NULL,
                        [PayloadSource] nvarchar(128) NOT NULL,
                        [PetsProcessed] int NOT NULL,
                        [ProvidersProcessed] int NOT NULL,
                        [RequestsProcessed] int NOT NULL,
                        [SyncedAt] datetime2 NOT NULL,
                        [Notes] nvarchar(max) NULL,
                        CONSTRAINT [PK_FirebaseSyncLogs] PRIMARY KEY ([Id])
                    );
                END
            ");

            // PetProfiles tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'PetProfiles')
                BEGIN
                    CREATE TABLE [PetProfiles] (
                        [Id] uniqueidentifier NOT NULL,
                        [FirebaseId] nvarchar(450) NOT NULL,
                        [Name] nvarchar(256) NOT NULL,
                        [Species] nvarchar(128) NOT NULL,
                        [Breed] nvarchar(128) NULL,
                        [Age] int NULL,
                        [VaccinationStatus] nvarchar(256) NULL,
                        [HealthNotes] nvarchar(max) NULL,
                        [OwnerName] nvarchar(256) NOT NULL,
                        [OwnerContact] nvarchar(256) NOT NULL,
                        [CreatedAt] datetime2 NOT NULL,
                        [UpdatedAt] datetime2 NOT NULL,
                        CONSTRAINT [PK_PetProfiles] PRIMARY KEY ([Id])
                    );
                    CREATE UNIQUE INDEX [IX_PetProfiles_FirebaseId] ON [PetProfiles]([FirebaseId]);
                END
            ");

            // ServiceProviders tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'ServiceProviders')
                BEGIN
                    CREATE TABLE [ServiceProviders] (
                        [Id] uniqueidentifier NOT NULL,
                        [FirebaseId] nvarchar(450) NOT NULL,
                        [Name] nvarchar(256) NOT NULL,
                        [ServiceType] nvarchar(128) NOT NULL,
                        [Description] nvarchar(max) NULL,
                        [Location] nvarchar(256) NOT NULL,
                        [ContactInfo] nvarchar(256) NULL,
                        [Rating] decimal(3,2) NULL,
                        [OffersLiveTracking] bit NOT NULL,
                        [OffersVideoCall] bit NOT NULL,
                        [CreatedAt] datetime2 NOT NULL,
                        [UpdatedAt] datetime2 NOT NULL,
                        CONSTRAINT [PK_ServiceProviders] PRIMARY KEY ([Id])
                    );
                    CREATE UNIQUE INDEX [IX_ServiceProviders_FirebaseId] ON [ServiceProviders]([FirebaseId]);
                END
            ");

            // Users tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Users')
                BEGIN
                    CREATE TABLE [Users] (
                        [Id] int NOT NULL IDENTITY(1,1),
                        [FirebaseUid] nvarchar(450) NULL,
                        [Email] nvarchar(450) NOT NULL,
                        [PasswordHash] nvarchar(max) NULL,
                        [DisplayName] nvarchar(max) NOT NULL,
                        [PhotoUrl] nvarchar(max) NULL,
                        [Provider] nvarchar(max) NOT NULL,
                        [CreatedAt] datetime2 NOT NULL,
                        [UpdatedAt] datetime2 NULL,
                        [IsActive] bit NOT NULL,
                        [PasswordResetToken] nvarchar(max) NULL,
                        [PasswordResetTokenExpiry] datetime2 NULL,
                        CONSTRAINT [PK_Users] PRIMARY KEY ([Id])
                    );
                    CREATE UNIQUE INDEX [IX_Users_Email] ON [Users]([Email]);
                    CREATE UNIQUE INDEX [IX_Users_FirebaseUid] ON [Users]([FirebaseUid]) WHERE [FirebaseUid] IS NOT NULL;
                END
            ");

            // ServiceRequests tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'ServiceRequests')
                BEGIN
                    CREATE TABLE [ServiceRequests] (
                        [Id] uniqueidentifier NOT NULL,
                        [FirebaseId] nvarchar(450) NOT NULL,
                        [PetProfileId] uniqueidentifier NOT NULL,
                        [ServiceProviderId] uniqueidentifier NOT NULL,
                        [ServiceType] nvarchar(128) NOT NULL,
                        [PreferredDate] datetime2 NOT NULL,
                        [Status] nvarchar(64) NOT NULL,
                        [Notes] nvarchar(max) NULL,
                        [LiveTrackingUrl] nvarchar(512) NULL,
                        [VideoCallEnabled] bit NOT NULL,
                        [CreatedAt] datetime2 NOT NULL,
                        [UpdatedAt] datetime2 NOT NULL,
                        CONSTRAINT [PK_ServiceRequests] PRIMARY KEY ([Id]),
                        CONSTRAINT [FK_ServiceRequests_PetProfiles_PetProfileId] FOREIGN KEY ([PetProfileId]) REFERENCES [PetProfiles]([Id]),
                        CONSTRAINT [FK_ServiceRequests_ServiceProviders_ServiceProviderId] FOREIGN KEY ([ServiceProviderId]) REFERENCES [ServiceProviders]([Id])
                    );
                    CREATE UNIQUE INDEX [IX_ServiceRequests_FirebaseId] ON [ServiceRequests]([FirebaseId]);
                    CREATE INDEX [IX_ServiceRequests_PetProfileId] ON [ServiceRequests]([PetProfileId]);
                    CREATE INDEX [IX_ServiceRequests_ServiceProviderId] ON [ServiceRequests]([ServiceProviderId]);
                END
            ");

            // UserComments tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'UserComments')
                BEGIN
                    CREATE TABLE [UserComments] (
                        [Id] int NOT NULL IDENTITY(1,1),
                        [UserId] int NOT NULL,
                        [CardId] nvarchar(200) NOT NULL,
                        [Message] nvarchar(2000) NOT NULL,
                        [Rating] int NOT NULL,
                        [AuthorName] nvarchar(200) NOT NULL,
                        [AuthorAvatar] nvarchar(max) NULL,
                        [CreatedAt] datetime2 NOT NULL,
                        CONSTRAINT [PK_UserComments] PRIMARY KEY ([Id]),
                        CONSTRAINT [FK_UserComments_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE
                    );
                    CREATE INDEX [IX_UserComments_UserId] ON [UserComments]([UserId]);
                END
            ");

            // UserFavorites tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'UserFavorites')
                BEGIN
                    CREATE TABLE [UserFavorites] (
                        [Id] int NOT NULL IDENTITY(1,1),
                        [UserId] int NOT NULL,
                        [Title] nvarchar(200) NOT NULL,
                        [Subtitle] nvarchar(500) NULL,
                        [ImageUrl] nvarchar(1000) NULL,
                        [ProfileImageUrl] nvarchar(1000) NULL,
                        [Tip] nvarchar(50) NOT NULL,
                        [CreatedAt] datetime2 NOT NULL,
                        CONSTRAINT [PK_UserFavorites] PRIMARY KEY ([Id]),
                        CONSTRAINT [FK_UserFavorites_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE
                    );
                    CREATE INDEX [IX_UserFavorites_UserId] ON [UserFavorites]([UserId]);
                END
            ");

            // UserRequests tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'UserRequests')
                BEGIN
                    CREATE TABLE [UserRequests] (
                        [Id] int NOT NULL IDENTITY(1,1),
                        [UserId] int NOT NULL,
                        [PetName] nvarchar(200) NOT NULL,
                        [ServiceName] nvarchar(100) NOT NULL,
                        [UserPhoto] nvarchar(max) NULL,
                        [StartDate] datetime2 NOT NULL,
                        [EndDate] datetime2 NOT NULL,
                        [DayDiff] int NOT NULL,
                        [Note] nvarchar(1000) NULL,
                        [Location] nvarchar(500) NULL,
                        [CreatedAt] datetime2 NOT NULL,
                        [UpdatedAt] datetime2 NOT NULL,
                        CONSTRAINT [PK_UserRequests] PRIMARY KEY ([Id]),
                        CONSTRAINT [FK_UserRequests_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE
                    );
                    CREATE INDEX [IX_UserRequests_UserId] ON [UserRequests]([UserId]);
                END
            ");

            // UserServices tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'UserServices')
                BEGIN
                    CREATE TABLE [UserServices] (
                        [Id] int NOT NULL IDENTITY(1,1),
                        [UserId] int NOT NULL,
                        [ServiceName] nvarchar(200) NOT NULL,
                        [ServiceIcon] nvarchar(100) NULL,
                        [Price] nvarchar(50) NULL,
                        [Description] nvarchar(1000) NULL,
                        [Address] nvarchar(500) NOT NULL,
                        [CreatedAt] datetime2 NOT NULL,
                        [UpdatedAt] datetime2 NOT NULL,
                        CONSTRAINT [PK_UserServices] PRIMARY KEY ([Id]),
                        CONSTRAINT [FK_UserServices_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE
                    );
                    CREATE INDEX [IX_UserServices_UserId] ON [UserServices]([UserId]);
                END
            ");

            // Messages tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Messages')
                BEGIN
                    CREATE TABLE [Messages] (
                        [Id] int NOT NULL IDENTITY(1,1),
                        [SenderId] int NOT NULL,
                        [ReceiverId] int NOT NULL,
                        [JobId] int NOT NULL,
                        [MessageText] nvarchar(2000) NOT NULL,
                        [CreatedAt] datetime2 NOT NULL,
                        CONSTRAINT [PK_Messages] PRIMARY KEY ([Id]),
                        CONSTRAINT [FK_Messages_UserRequests_JobId] FOREIGN KEY ([JobId]) REFERENCES [UserRequests]([Id]),
                        CONSTRAINT [FK_Messages_Users_ReceiverId] FOREIGN KEY ([ReceiverId]) REFERENCES [Users]([Id]),
                        CONSTRAINT [FK_Messages_Users_SenderId] FOREIGN KEY ([SenderId]) REFERENCES [Users]([Id])
                    );
                    CREATE INDEX [IX_Messages_JobId] ON [Messages]([JobId]);
                    CREATE INDEX [IX_Messages_ReceiverId] ON [Messages]([ReceiverId]);
                    CREATE INDEX [IX_Messages_SenderId] ON [Messages]([SenderId]);
                END
            ");

            // Notifications tablosunu IF NOT EXISTS kontrolü ile oluştur
            migrationBuilder.Sql(@"
                IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Notifications')
                BEGIN
                    CREATE TABLE [Notifications] (
                        [Id] int NOT NULL IDENTITY(1,1),
                        [UserId] int NOT NULL,
                        [Type] nvarchar(50) NOT NULL,
                        [Title] nvarchar(200) NOT NULL,
                        [RelatedUserId] int NULL,
                        [RelatedJobId] int NULL,
                        [CreatedAt] datetime2 NOT NULL,
                        [IsRead] bit NOT NULL,
                        CONSTRAINT [PK_Notifications] PRIMARY KEY ([Id]),
                        CONSTRAINT [FK_Notifications_UserRequests_RelatedJobId] FOREIGN KEY ([RelatedJobId]) REFERENCES [UserRequests]([Id]),
                        CONSTRAINT [FK_Notifications_Users_RelatedUserId] FOREIGN KEY ([RelatedUserId]) REFERENCES [Users]([Id]),
                        CONSTRAINT [FK_Notifications_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE
                    );
                    CREATE INDEX [IX_Notifications_RelatedJobId] ON [Notifications]([RelatedJobId]);
                    CREATE INDEX [IX_Notifications_RelatedUserId] ON [Notifications]([RelatedUserId]);
                    CREATE INDEX [IX_Notifications_UserId] ON [Notifications]([UserId]);
                END
            ");

            // Index'ler zaten tablo oluşturma SQL'lerinde eklendi, burada tekrar eklemeye gerek yok
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "FirebaseSyncLogs");

            migrationBuilder.DropTable(
                name: "Messages");

            migrationBuilder.DropTable(
                name: "Notifications");

            migrationBuilder.DropTable(
                name: "ServiceRequests");

            migrationBuilder.DropTable(
                name: "UserComments");

            migrationBuilder.DropTable(
                name: "UserFavorites");

            migrationBuilder.DropTable(
                name: "UserServices");

            migrationBuilder.DropTable(
                name: "UserRequests");

            migrationBuilder.DropTable(
                name: "PetProfiles");

            migrationBuilder.DropTable(
                name: "ServiceProviders");

            migrationBuilder.DropTable(
                name: "Users");
        }
    }
}
