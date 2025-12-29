-- Notifications tablosunu oluştur (eğer yoksa)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Notifications')
BEGIN
    CREATE TABLE [Notifications] (
        [Id] INT PRIMARY KEY IDENTITY(1,1),
        [UserId] INT NOT NULL,
        [Type] NVARCHAR(50) NOT NULL,
        [Title] NVARCHAR(200) NOT NULL,
        [RelatedUserId] INT NULL,
        [RelatedJobId] INT NULL,
        [CreatedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [IsRead] BIT NOT NULL DEFAULT 0,
        
        CONSTRAINT [FK_Notifications_Users_User] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_Notifications_Users_RelatedUser] FOREIGN KEY ([RelatedUserId]) REFERENCES [Users]([Id]),
        CONSTRAINT [FK_Notifications_UserRequests_RelatedJob] FOREIGN KEY ([RelatedJobId]) REFERENCES [UserRequests]([Id])
    );

    CREATE INDEX [IX_Notifications_UserId] ON [Notifications]([UserId]);
    CREATE INDEX [IX_Notifications_Type] ON [Notifications]([Type]);
    CREATE INDEX [IX_Notifications_CreatedAt] ON [Notifications]([CreatedAt]);
    CREATE INDEX [IX_Notifications_IsRead] ON [Notifications]([IsRead]);
    
    PRINT 'Notifications tablosu başarıyla oluşturuldu!';
END
ELSE
BEGIN
    PRINT 'Notifications tablosu zaten mevcut.';
END
GO

