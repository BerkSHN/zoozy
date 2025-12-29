-- Bu script migration geçmişine InitialCreate migration'ını ekler
-- Böylece EF Core bu migration'ı zaten uygulanmış olarak görür

-- Migration geçmiş tablosu yoksa oluştur
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = '__EFMigrationsHistory')
BEGIN
    CREATE TABLE [__EFMigrationsHistory] (
        [MigrationId] nvarchar(150) NOT NULL,
        [ProductVersion] nvarchar(32) NOT NULL,
        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId])
    );
END
GO

-- InitialCreate migration'ını geçmişe ekle (eğer yoksa)
IF NOT EXISTS (SELECT * FROM [__EFMigrationsHistory] WHERE [MigrationId] = '20251222124535_InitialCreate')
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES ('20251222124535_InitialCreate', '8.0.8');
    PRINT 'Migration geçmişine eklendi: 20251222124535_InitialCreate';
END
ELSE
BEGIN
    PRINT 'Migration zaten geçmişte mevcut: 20251222124535_InitialCreate';
END
GO

