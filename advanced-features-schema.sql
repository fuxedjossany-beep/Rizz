-- Tabela para notificações
CREATE TABLE IF NOT EXISTS notifications (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    data JSONB DEFAULT '{}',
    read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para analytics de loja
CREATE TABLE IF NOT EXISTS store_analytics (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
    views INTEGER DEFAULT 0,
    unique_visitors INTEGER DEFAULT 0,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para movimentos de stock
CREATE TABLE IF NOT EXISTS stock_movements (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    old_stock INTEGER NOT NULL,
    new_stock INTEGER NOT NULL,
    difference INTEGER NOT NULL,
    reason VARCHAR(50) NOT NULL,
    order_id UUID REFERENCES orders(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para configurações de inventário
CREATE TABLE IF NOT EXISTS inventory_settings (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE UNIQUE,
    low_stock_threshold INTEGER DEFAULT 5,
    out_of_stock_alerts BOOLEAN DEFAULT TRUE,
    low_stock_alerts BOOLEAN DEFAULT TRUE,
    forecast_alerts BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para backups
CREATE TABLE IF NOT EXISTS backups (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    filename VARCHAR(255) NOT NULL,
    size BIGINT NOT NULL,
    type VARCHAR(50) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para agendamento de backups
CREATE TABLE IF NOT EXISTS backup_schedules (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE UNIQUE,
    frequency VARCHAR(20) NOT NULL,
    enabled BOOLEAN DEFAULT TRUE,
    next_backup TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para templates do WhatsApp
CREATE TABLE IF NOT EXISTS whatsapp_templates (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    template TEXT NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(store_id, name)
);

-- Tabela para automação do WhatsApp
CREATE TABLE IF NOT EXISTS whatsapp_automation (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE UNIQUE,
    auto_welcome BOOLEAN DEFAULT FALSE,
    auto_order_confirmation BOOLEAN DEFAULT FALSE,
    auto_shipping_notification BOOLEAN DEFAULT FALSE,
    auto_payment_reminder BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para interações do WhatsApp
CREATE TABLE IF NOT EXISTS whatsapp_interactions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL,
    data JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para notas de clientes
CREATE TABLE IF NOT EXISTS customer_notes (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
    customer_email VARCHAR(255) NOT NULL,
    note TEXT NOT NULL,
    created_by UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para preferências de clientes
CREATE TABLE IF NOT EXISTS customer_preferences (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
    customer_email VARCHAR(255) NOT NULL,
    is_favorite BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(store_id, customer_email)
);

-- Tabela para preferências do usuário
CREATE TABLE IF NOT EXISTS user_preferences (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE UNIQUE,
    onboarding_completed BOOLEAN DEFAULT FALSE,
    theme VARCHAR(20) DEFAULT 'light',
    language VARCHAR(10) DEFAULT 'pt',
    notifications_enabled BOOLEAN DEFAULT TRUE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Adicionar campo whatsapp_number à tabela stores se não existir
ALTER TABLE stores ADD COLUMN IF NOT EXISTS whatsapp_number VARCHAR(20);

-- Índices para melhor performance
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(read);
CREATE INDEX IF NOT EXISTS idx_stock_movements_product_id ON stock_movements(product_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_created_at ON stock_movements(created_at);
CREATE INDEX IF NOT EXISTS idx_store_analytics_store_id ON store_analytics(store_id);
CREATE INDEX IF NOT EXISTS idx_whatsapp_interactions_store_id ON whatsapp_interactions(store_id);
CREATE INDEX IF NOT EXISTS idx_whatsapp_interactions_created_at ON whatsapp_interactions(created_at);
CREATE INDEX IF NOT EXISTS idx_customer_notes_store_id ON customer_notes(store_id);
CREATE INDEX IF NOT EXISTS idx_customer_notes_customer_email ON customer_notes(customer_email);

-- RLS (Row Level Security) policies
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE store_analytics ENABLE ROW LEVEL SECURITY;
ALTER TABLE stock_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE backups ENABLE ROW LEVEL SECURITY;
ALTER TABLE backup_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE whatsapp_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE whatsapp_automation ENABLE ROW LEVEL SECURITY;
ALTER TABLE whatsapp_interactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_preferences ENABLE ROW LEVEL SECURITY;

-- Policies para notifications
CREATE POLICY "Users can view their own notifications" ON notifications
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own notifications" ON notifications
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own notifications" ON notifications
    FOR UPDATE USING (auth.uid() = user_id);

-- Policies para store_analytics
CREATE POLICY "Store owners can manage analytics" ON store_analytics
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM stores 
            WHERE stores.id = store_analytics.store_id 
            AND stores.user_id = auth.uid()
        )
    );

-- Policies para stock_movements
CREATE POLICY "Store owners can view stock movements" ON stock_movements
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM products 
            JOIN stores ON products.store_id = stores.id
            WHERE products.id = stock_movements.product_id 
            AND stores.user_id = auth.uid()
        )
    );

CREATE POLICY "Store owners can insert stock movements" ON stock_movements
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM products 
            JOIN stores ON products.store_id = stores.id
            WHERE products.id = stock_movements.product_id 
            AND stores.user_id = auth.uid()
        )
    );

-- Policies para inventory_settings
CREATE POLICY "Store owners can manage inventory settings" ON inventory_settings
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM stores 
            WHERE stores.id = inventory_settings.store_id 
            AND stores.user_id = auth.uid()
        )
    );

-- Policies para backups
CREATE POLICY "Users can manage their backups" ON backups
    FOR ALL USING (auth.uid() = user_id);

-- Policies para backup_schedules
CREATE POLICY "Store owners can manage backup schedules" ON backup_schedules
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM stores 
            WHERE stores.id = backup_schedules.store_id 
            AND stores.user_id = auth.uid()
        )
    );

-- Policies para whatsapp_templates
CREATE POLICY "Store owners can manage WhatsApp templates" ON whatsapp_templates
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM stores 
            WHERE stores.id = whatsapp_templates.store_id 
            AND stores.user_id = auth.uid()
        )
    );

-- Policies para whatsapp_automation
CREATE POLICY "Store owners can manage WhatsApp automation" ON whatsapp_automation
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM stores 
            WHERE stores.id = whatsapp_automation.store_id 
            AND stores.user_id = auth.uid()
        )
    );

-- Policies para whatsapp_interactions
CREATE POLICY "Store owners can view WhatsApp interactions" ON whatsapp_interactions
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM stores 
            WHERE stores.id = whatsapp_interactions.store_id 
            AND stores.user_id = auth.uid()
        )
    );

CREATE POLICY "Store owners can insert WhatsApp interactions" ON whatsapp_interactions
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM stores 
            WHERE stores.id = whatsapp_interactions.store_id 
            AND stores.user_id = auth.uid()
        )
    );

-- Policies para customer_notes
CREATE POLICY "Store owners can manage customer notes" ON customer_notes
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM stores 
            WHERE stores.id = customer_notes.store_id 
            AND stores.user_id = auth.uid()
        )
    );

-- Policies para customer_preferences
CREATE POLICY "Store owners can manage customer preferences" ON customer_preferences
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM stores 
            WHERE stores.id = customer_preferences.store_id 
            AND stores.user_id = auth.uid()
        )
    );

-- Policies para user_preferences
CREATE POLICY "Users can manage their own preferences" ON user_preferences
    FOR ALL USING (auth.uid() = user_id);

-- Função para limpar notificações antigas (executar mensalmente)
CREATE OR REPLACE FUNCTION cleanup_old_notifications()
RETURNS void AS $$
BEGIN
    DELETE FROM notifications 
    WHERE created_at < NOW() - INTERVAL '90 days';
END;
$$ LANGUAGE plpgsql;

-- Função para atualizar analytics de loja
CREATE OR REPLACE FUNCTION update_store_analytics(store_uuid UUID, is_unique_visitor BOOLEAN DEFAULT FALSE)
RETURNS void AS $$
BEGIN
    INSERT INTO store_analytics (store_id, views, unique_visitors)
    VALUES (store_uuid, 1, CASE WHEN is_unique_visitor THEN 1 ELSE 0 END)
    ON CONFLICT (store_id)
    DO UPDATE SET
        views = store_analytics.views + 1,
        unique_visitors = store_analytics.unique_visitors + CASE WHEN is_unique_visitor THEN 1 ELSE 0 END,
        updated_at = NOW();
END;
$$ LANGUAGE plpgsql;